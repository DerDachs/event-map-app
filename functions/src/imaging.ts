import type { PixelRect } from "./tiles.js";

/** The image operations the tiled analysis needs; implemented with sharp. */
export interface Imaging {
  /** Size after applying the EXIF orientation. */
  size(image: Buffer): Promise<{ width: number; height: number }>;
  /** Image with the EXIF orientation applied (same bytes if there is none). */
  orient(image: Buffer): Promise<Buffer>;
  /** Cuts out [rect] and scales it so that its long edge is [longEdge] pixels (JPEG). */
  crop(image: Buffer, rect: PixelRect, longEdge: number): Promise<Buffer>;
  /** Draws hollow rings at positions on the image's 0..1000 grid (JPEG). */
  drawRings(image: Buffer, points: Array<{ x: number; y: number }>): Promise<Buffer>;
}

// Minimal view of the parts of sharp that are used here.
interface SharpInstance {
  metadata(): Promise<{ width?: number; height?: number; orientation?: number }>;
  rotate(): SharpInstance;
  extract(r: { left: number; top: number; width: number; height: number }): SharpInstance;
  resize(o: { width: number; height: number; fit: "fill"; kernel: "lanczos3" }): SharpInstance;
  composite(layers: Array<{ input: Buffer; left: number; top: number }>): SharpInstance;
  jpeg(o: { quality: number }): SharpInstance;
  toBuffer(): Promise<Buffer>;
}
type SharpFactory = (input: Buffer) => SharpInstance;

const QUALITY = 92;

/**
 * Loads sharp lazily. Without it (package not installed) the analysis still
 * works, but reads the plan as one image like before.
 */
export async function loadImaging(): Promise<Imaging | null> {
  let sharp: SharpFactory;
  try {
    const name = "sharp"; // keeps the optional dependency out of the type check
    const mod = (await import(name)) as { default?: SharpFactory };
    sharp = (mod.default ?? (mod as unknown)) as SharpFactory;
  } catch {
    return null;
  }

  const orient = async (image: Buffer) => {
    const { orientation } = await sharp(image).metadata();
    return orientation && orientation > 1 ? sharp(image).rotate().jpeg({ quality: 95 }).toBuffer() : image;
  };

  return {
    orient,
    async size(image) {
      const { width, height } = await sharp(image).metadata();
      if (!width || !height) throw new Error("Unreadable image");
      return { width, height };
    },
    async crop(image, rect, longEdge) {
      const scale = longEdge / Math.max(rect.width, rect.height);
      return sharp(image)
        .extract(rect)
        .resize({
          width: Math.max(1, Math.round(rect.width * scale)),
          height: Math.max(1, Math.round(rect.height * scale)),
          fit: "fill",
          kernel: "lanczos3",
        })
        .jpeg({ quality: QUALITY })
        .toBuffer();
    },
    async drawRings(image, points) {
      const { width = 0, height = 0 } = await sharp(image).metadata();
      // Rings only, no text: server fonts are not guaranteed and a ring leaves
      // the marker underneath visible.
      const radius = Math.max(9, Math.round(Math.max(width, height) * 0.011));
      const rings = points
        .map((p) => {
          const cx = ((p.x / 1000) * width).toFixed(1);
          const cy = ((p.y / 1000) * height).toFixed(1);
          return (
            `<circle cx="${cx}" cy="${cy}" r="${radius + 1}" fill="none" stroke="#fff" stroke-width="4.5"/>` +
            `<circle cx="${cx}" cy="${cy}" r="${radius}" fill="none" stroke="#ff00ff" stroke-width="2.5"/>`
          );
        })
        .join("");
      const svg = Buffer.from(`<svg xmlns="http://www.w3.org/2000/svg" width="${width}" height="${height}">${rings}</svg>`);
      return sharp(image).composite([{ input: svg, left: 0, top: 0 }]).jpeg({ quality: QUALITY }).toBuffer();
    },
  };
}
