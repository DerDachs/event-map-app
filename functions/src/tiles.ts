/**
 * Pure geometry and merge logic for the tiled plan analysis (no image or
 * network access, so it can be unit-tested). All plan coordinates use the
 * 0..1000 grid with the origin at the top left of the plan image.
 */

export interface PixelRect {
  left: number;
  top: number;
  width: number;
  height: number;
}

export interface Tile {
  index: number;
  col: number;
  row: number;
  cols: number;
  rows: number;
  rect: PixelRect;
}

export interface TileOptions {
  /** Aim for tiles of about this many source pixels per edge. */
  targetEdge?: number;
  /** Fraction of a tile that overlaps its neighbour. */
  overlap?: number;
  maxPerAxis?: number;
}

/**
 * Splits an image into overlapping tiles, so that small markers are shown to
 * the model at (close to) their native resolution instead of after the
 * downscaling that a single large image goes through. Small images stay one tile.
 */
export function planTiles(width: number, height: number, options: TileOptions = {}): Tile[] {
  const { targetEdge = 900, overlap = 0.15, maxPerAxis = 4 } = options;
  const cols = Math.min(maxPerAxis, Math.max(1, Math.ceil(width / targetEdge)));
  const rows = Math.min(maxPerAxis, Math.max(1, Math.ceil(height / targetEdge)));
  if (cols === 1 && rows === 1) {
    return [{ index: 0, col: 0, row: 0, cols: 1, rows: 1, rect: { left: 0, top: 0, width, height } }];
  }
  // n tiles of size t with step t*(1-overlap) cover the axis exactly when
  // t = size / (1 + (n-1)*(1-overlap)).
  const span = (size: number, n: number) => {
    const t = n === 1 ? size : size / (1 + (n - 1) * (1 - overlap));
    return { t, step: n === 1 ? 0 : t * (1 - overlap) };
  };
  const sx = span(width, cols);
  const sy = span(height, rows);
  const tiles: Tile[] = [];
  for (let row = 0; row < rows; row++) {
    for (let col = 0; col < cols; col++) {
      const left = Math.round(col * sx.step);
      const top = Math.round(row * sy.step);
      const right = col === cols - 1 ? width : Math.min(width, Math.round(col * sx.step + sx.t));
      const bottom = row === rows - 1 ? height : Math.min(height, Math.round(row * sy.step + sy.t));
      tiles.push({
        index: tiles.length,
        col,
        row,
        cols,
        rows,
        rect: { left, top, width: right - left, height: bottom - top },
      });
    }
  }
  return tiles;
}

/** The part of the full-plan grid (0..1000) that a tile covers. */
export function tileBounds(tile: Tile, width: number, height: number) {
  return {
    x0: Math.round((tile.rect.left / width) * 1000),
    y0: Math.round((tile.rect.top / height) * 1000),
    x1: Math.round(((tile.rect.left + tile.rect.width) / width) * 1000),
    y1: Math.round(((tile.rect.top + tile.rect.height) / height) * 1000),
  };
}

/** Tile-local grid (0..1000 over the tile) -> full-plan grid (0..1000). */
export function tileToGlobal(
  tile: Tile,
  width: number,
  height: number,
  x: number,
  y: number,
): { x: number; y: number } {
  return {
    x: ((tile.rect.left + (x / 1000) * tile.rect.width) / width) * 1000,
    y: ((tile.rect.top + (y / 1000) * tile.rect.height) / height) * 1000,
  };
}

/** Full-plan grid -> tile-local grid. May fall outside 0..1000 if the point is not in the tile. */
export function globalToTile(
  tile: Tile,
  width: number,
  height: number,
  x: number,
  y: number,
): { x: number; y: number } {
  return {
    x: (((x / 1000) * width - tile.rect.left) / tile.rect.width) * 1000,
    y: (((y / 1000) * height - tile.rect.top) / tile.rect.height) * 1000,
  };
}

export type Confidence = "low" | "medium" | "high";

export interface Detection {
  label: string;
  number: string | null;
  category: string;
  x: number;
  y: number;
  confidence: Confidence;
  /** Tiles that saw this stand; detections of one tile are never merged with each other. */
  tiles: number[];
  /** Distance of the detection from the nearest edge of its tile, in tile units (0..500). */
  edgeDistance: number;
}

const CONFIDENCE_RANK: Record<Confidence, number> = { low: 0, medium: 1, high: 2 };

const isCompatible = (a: string | null, b: string | null) =>
  a === null || b === null || a.trim().toLowerCase() === b.trim().toLowerCase();

const isGenericLabel = (label: string) => label.trim() === "" || /^(stand|bude|box|kästchen)\b[\s\d()a-zäöü-]*$/i.test(label.trim());

/**
 * Merges detections of overlapping tiles. Two detections are the same stand
 * when they come from different tiles, lie close together and their stand
 * numbers do not contradict each other. Detections of the same tile are
 * always kept apart - neighbouring boxes can be only a few units away.
 */
export function mergeDetections(detections: Detection[], radius = 9): Detection[] {
  const ordered = [...detections].sort(
    (a, b) =>
      CONFIDENCE_RANK[b.confidence] - CONFIDENCE_RANK[a.confidence] || b.edgeDistance - a.edgeDistance,
  );
  const kept: Detection[] = [];
  for (const det of ordered) {
    let best: Detection | null = null;
    let bestDistance = radius;
    for (const other of kept) {
      if (det.tiles.some((t) => other.tiles.includes(t))) continue;
      if (!isCompatible(det.number, other.number)) continue;
      const distance = Math.hypot(det.x - other.x, det.y - other.y);
      if (distance < bestDistance) {
        best = other;
        bestDistance = distance;
      }
    }
    if (!best) {
      kept.push({ ...det, tiles: [...det.tiles] });
      continue;
    }
    best.tiles.push(...det.tiles);
    best.number ??= det.number;
    if (isGenericLabel(best.label) && !isGenericLabel(det.label)) best.label = det.label;
    // Keep the position from the view in which the stand was more central.
    if (det.edgeDistance > best.edgeDistance) {
      best.x = det.x;
      best.y = det.y;
      best.edgeDistance = det.edgeDistance;
    }
  }
  return kept;
}

/**
 * Stand numbers that the plan's numbering suggests but that were not found.
 * Without a known range the highest number found is taken as the end, but
 * only for plans with enough numbers to make that plausible.
 */
export function missingNumbers(
  found: Array<string | null>,
  range?: { min: number; max: number } | null,
): number[] {
  const numbers = new Set<number>();
  for (const n of found) {
    if (n && /^\d{1,3}$/.test(n.trim())) numbers.add(Number(n.trim()));
  }
  let min = range?.min;
  let max = range?.max;
  if (min === undefined || max === undefined) {
    if (numbers.size < 8) return [];
    min = 1;
    max = Math.max(...numbers);
  }
  if (max - min > 300) return [];
  const missing: number[] = [];
  for (let n = min; n <= max; n++) if (!numbers.has(n)) missing.push(n);
  // Many gaps mean the numbering is not a plain 1..N sequence (letters, blocks, ...).
  if (!range && missing.length > numbers.size * 0.5) return [];
  return missing;
}

export interface Box {
  x0: number;
  y0: number;
  x1: number;
  y1: number;
}

export const insideBox = (box: Box, x: number, y: number) =>
  x >= Math.min(box.x0, box.x1) &&
  x <= Math.max(box.x0, box.x1) &&
  y >= Math.min(box.y0, box.y1) &&
  y <= Math.max(box.y0, box.y1);

/** Tile notes that only describe the crop itself or what was left out are of no use to the organiser. */
export const isTileNoise = (note: string) =>
  /ausschnitt|kachel|nachbar|angeschnitten|keine (farbigen )?(stände|standwürfel)|nicht als st(?:and|änd)e? (?:erfasst|übernommen)|wurden? nicht (?:als st(?:and|änd)e? )?erfasst/i.test(
    note,
  );
