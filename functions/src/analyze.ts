import Anthropic from "@anthropic-ai/sdk";
import { betaZodOutputFormat } from "@anthropic-ai/sdk/helpers/beta/zod";
import type { z } from "zod";
import { type Imaging, loadImaging } from "./imaging.js";
import { REVIEW_PROMPT, SURVEY_PROMPT, TILE_PROMPT } from "./prompt.js";
import {
  type PlanAnalysis,
  type PlanSurvey,
  PlanSurveySchema,
  type TileReview,
  TileReviewSchema,
  type TileStands,
  TileStandsSchema,
} from "./schema.js";
import {
  type Detection,
  type Tile,
  globalToTile,
  insideBox,
  isTileNoise,
  mergeDetections,
  missingNumbers,
  planTiles,
  tileBounds,
  tileToGlobal,
} from "./tiles.js";

export const SUPPORTED_TYPES = ["image/png", "image/jpeg", "image/webp"] as const;
export type SupportedType = (typeof SUPPORTED_TYPES)[number];

export class PlanAnalysisError extends Error {
  constructor(
    readonly code: "failed-precondition" | "internal",
    message: string,
  ) {
    super(message);
  }
}

const MODEL = "claude-opus-5-5";
/** Long edge of the tile images sent to Claude (the API shrinks larger images anyway). */
const TILE_LONG_EDGE = 1568;
/** Reading the stands is the part where recall matters, so it gets the most effort. */
const SURVEY_EFFORT = "high" as const;
const DETECT_EFFORT = "high" as const;
const REVIEW_EFFORT = "medium" as const;
const CONCURRENCY = 4;
/** A tile with at least this many stands is read again in four parts (dense market squares). */
const DENSE_TILE_STANDS = 30;

const clamp = (v: number) => Math.min(1000, Math.max(0, v));

type StreamParams = Parameters<Anthropic["beta"]["messages"]["stream"]>[0];
type Content = Exclude<StreamParams["messages"][number]["content"], string>;

export interface AnalyzeOptions {
  /** Image operations; loaded from sharp when omitted. `null` forces the single-image fallback. */
  imaging?: Imaging | null;
  /** Second pass per tile that looks for stands without a ring. Default true. */
  review?: boolean;
  /** Receives intermediate results (tile images, JSON) for inspection. */
  onDebug?: (name: string, data: Buffer | unknown) => void;
}

/** One structured Claude call. */
async function ask<T>(
  client: Anthropic,
  schema: z.ZodType<T>,
  system: string,
  content: Content,
  effort: "low" | "medium" | "high",
): Promise<T> {
  const message = await client.beta.messages
    .stream({
      model: MODEL,
      max_tokens: 48000,
      betas: ["server-side-fallback-2026-07-01"],
      fallbacks: "default",
      output_config: { effort, format: betaZodOutputFormat(schema) },
      system,
      messages: [{ role: "user", content }],
    })
    .finalMessage();

  if (message.stop_reason === "refusal") {
    throw new PlanAnalysisError("failed-precondition", "Die KI konnte diesen Plan nicht verarbeiten.");
  }
  if (message.stop_reason === "max_tokens" || !message.parsed_output) {
    throw new PlanAnalysisError("internal", "Die KI-Antwort war unvollständig. Bitte erneut versuchen.");
  }
  return message.parsed_output as T;
}

const imageBlock = (data: Buffer, mediaType: string) =>
  ({
    type: "image" as const,
    source: { type: "base64" as const, media_type: mediaType as SupportedType, data: data.toString("base64") },
  });

/** Runs [fn] over [items] with at most [limit] in flight, keeping the order. */
async function mapPool<T, R>(items: T[], limit: number, fn: (item: T) => Promise<R>): Promise<R[]> {
  const results = new Array<R>(items.length);
  let next = 0;
  const worker = async () => {
    while (next < items.length) {
      const i = next++;
      results[i] = await fn(items[i]);
    }
  };
  await Promise.all(Array.from({ length: Math.min(limit, items.length) }, worker));
  return results;
}

/** One retry for transient failures; refusals are not retried. */
async function withRetry<T>(fn: () => Promise<T>): Promise<T> {
  try {
    return await fn();
  } catch (err) {
    if (err instanceof PlanAnalysisError && err.code === "failed-precondition") throw err;
    return fn();
  }
}

function surveySummary(survey: PlanSurvey, tile: Tile, width: number, height: number): string {
  const lines: string[] = [];
  lines.push(`How stands are drawn in this plan: ${survey.markerStyle}`);
  if (survey.legend.length) {
    lines.push(
      "Legend:\n" + survey.legend.map((l) => `- ${l.marker}: ${l.meaning} (category ${l.category})`).join("\n"),
    );
  }
  if (survey.legendBox) {
    const a = globalToTile(tile, width, height, survey.legendBox.x0, survey.legendBox.y0);
    const b = globalToTile(tile, width, height, survey.legendBox.x1, survey.legendBox.y1);
    const overlaps = Math.max(a.x, b.x) > 0 && Math.min(a.x, b.x) < 1000 && Math.max(a.y, b.y) > 0 && Math.min(a.y, b.y) < 1000;
    if (overlaps) {
      lines.push(
        `The legend/key of the plan reaches into this tile (about x ${Math.round(Math.min(a.x, b.x))}-${Math.round(Math.max(a.x, b.x))}, y ${Math.round(Math.min(a.y, b.y))}-${Math.round(Math.max(a.y, b.y))} on this tile's grid). Do not report anything inside it.`,
      );
    }
  }
  if (survey.standNames.length) {
    lines.push(
      "Stand list of the plan (number: name):\n" +
        survey.standNames
          .slice(0, 250)
          .map((s) => `${s.number}: ${s.name}`)
          .join("\n"),
    );
  }
  if (survey.approxStandCount !== null) {
    lines.push(`The whole plan has roughly ${survey.approxStandCount} stand markers in total.`);
  }
  const b = tileBounds(tile, width, height);
  lines.push(
    b.x1 - b.x0 >= 995 && b.y1 - b.y0 >= 995
      ? "This is the whole plan."
      : `This tile covers x ${b.x0}-${b.x1}, y ${b.y0}-${b.y1} of the full plan's 0-1000 grid. Neighbouring tiles overlap by about 15 %.`,
  );
  return lines.join("\n\n");
}

const toDetection = (
  s: TileStands["stands"][number],
  tile: Tile,
  width: number,
  height: number,
): Detection => {
  const local = { x: clamp(s.x), y: clamp(s.y) };
  const global = tileToGlobal(tile, width, height, local.x, local.y);
  return {
    label: s.label.trim(),
    number: s.number?.trim() || null,
    category: s.category,
    x: global.x,
    y: global.y,
    confidence: s.confidence,
    tiles: [tile.index],
    edgeDistance: Math.min(local.x, 1000 - local.x, local.y, 1000 - local.y),
  };
};

const distance = (a: { x: number; y: number }, b: { x: number; y: number }) => Math.hypot(a.x - b.x, a.y - b.y);

function nearest(stands: Detection[], x: number, y: number, maxDistance: number): Detection | null {
  let best: Detection | null = null;
  let bestDistance = maxDistance;
  for (const s of stands) {
    const d = distance(s, { x, y });
    if (d < bestDistance) {
      best = s;
      bestDistance = d;
    }
  }
  return best;
}

/**
 * Lets Claude read every stand and landmark off a market plan image.
 *
 * 1. Survey of the whole plan: drawing style, legend, stand list, landmarks.
 * 2. The plan is cut into overlapping tiles and every tile is read at high
 *    resolution, so small coloured boxes are not lost to downscaling.
 * 3. Results are merged and every tile is reviewed once more with rings drawn
 *    around the stands found so far, to catch missed or misplaced ones.
 *
 * Without sharp the plan is read as one image (steps 1 and 2 only).
 */
export async function analyzePlanImage(
  client: Anthropic,
  image: Buffer,
  mediaType: SupportedType,
  locationHint: string | null,
  pdf?: { data: Buffer; page: number } | null,
  options: AnalyzeOptions = {},
): Promise<PlanAnalysis> {
  const imaging = options.imaging === undefined ? await loadImaging() : options.imaging;
  const debug = options.onDebug ?? (() => {});
  if (!imaging) console.warn("sharp is not installed: reading the plan as a single image.");

  const source = imaging ? await imaging.orient(image) : image;
  const size = imaging ? await imaging.size(source) : { width: 1, height: 1 };
  const sourceType = source === image ? mediaType : "image/jpeg";

  // 1. Survey of the whole plan.
  const hint = locationHint ? ` Ort laut Veranstalter: ${locationHint}` : "";
  const pdfNote = pdf
    ? ` Zusätzlich liegt das Original-PDF bei; das Bild ist Seite ${pdf.page} daraus. Nutze das PDF, um Beschriftungen, Standnamen und die Legende (auch auf anderen Seiten) exakt zu lesen. Alle Koordinaten beziehen sich ausschließlich auf das Bild.`
    : "";
  const survey = await ask(
    client,
    PlanSurveySchema,
    SURVEY_PROMPT,
    [
      ...(pdf
        ? [
            {
              type: "document" as const,
              source: {
                type: "base64" as const,
                media_type: "application/pdf" as const,
                data: pdf.data.toString("base64"),
              },
              title: "Lageplan (PDF)",
            },
          ]
        : []),
      imageBlock(source, sourceType),
      { type: "text", text: `Lageplan des Marktes.${hint}${pdfNote}` },
    ],
    SURVEY_EFFORT,
  );
  debug("survey.json", survey);

  // 2. Read the stands tile by tile.
  // Without image support the plan cannot be cut up: one tile covers it all.
  const tiles = imaging ? planTiles(size.width, size.height) : planTiles(1, 1);
  const warnings = survey.warnings.filter((w) => !isTileNoise(w));
  const tileNotes: string[] = [];
  const tileImages = new Map<number, { data: Buffer; type: string }>();
  const prepareTile = async (tile: Tile) => {
    if (!imaging) return { data: source, type: sourceType };
    const data = await imaging.crop(source, tile.rect, TILE_LONG_EDGE);
    debug(`tile-${tile.index}.jpg`, data);
    return { data, type: "image/jpeg" };
  };

  const detectTile = async (tile: Tile): Promise<Detection[] | null> => {
    try {
      const img = await prepareTile(tile);
      tileImages.set(tile.index, img);
      const result = await withRetry(() =>
        ask(
          client,
          TileStandsSchema,
          TILE_PROMPT,
          [
            imageBlock(img.data, img.type),
            { type: "text", text: surveySummary(survey, tile, size.width, size.height) },
          ],
          DETECT_EFFORT,
        ),
      );
      debug(`tile-${tile.index}.json`, result);
      for (const note of result.notes) {
        if (!isTileNoise(note) && !tileNotes.includes(note)) tileNotes.push(note);
      }
      return result.stands.map((s) => toDetection(s, tile, size.width, size.height));
    } catch (err) {
      if (err instanceof PlanAnalysisError && err.code === "failed-precondition" && tiles.length === 1) throw err;
      console.error(`Tile ${tile.index} failed`, err);
      warnings.push(
        tiles.length === 1 && tile.index === 0
          ? "Der Plan konnte nicht gelesen werden."
          : `Ein Bereich des Plans (Zeile ${tile.row + 1}, Spalte ${tile.col + 1}) konnte nicht gelesen werden – dort fehlen eventuell Stände.`,
      );
      return null;
    }
  };

  const perTile = await mapPool(tiles, CONCURRENCY, detectTile);
  if (perTile.every((r) => r === null)) {
    throw new PlanAnalysisError("internal", "Die KI-Analyse ist fehlgeschlagen. Bitte erneut versuchen.");
  }

  // Dense tiles are read again in smaller parts, which replace the coarse result.
  const leaves: Tile[] = [];
  const found: Detection[] = [];
  const refine: Tile[] = [];
  const fallback = new Map<number, Detection[]>(); // coarse result per part, used if the part fails
  let nextIndex = tiles.length;
  tiles.forEach((tile, i) => {
    const result = perTile[i];
    const parts =
      imaging && result && result.length >= DENSE_TILE_STANDS
        ? planTiles(tile.rect.width, tile.rect.height, {
            targetEdge: Math.ceil(Math.max(tile.rect.width, tile.rect.height) / 2),
          })
        : [];
    if (parts.length > 1) {
      for (const part of parts) {
        const placed = {
          ...part,
          index: nextIndex++,
          rect: { ...part.rect, left: part.rect.left + tile.rect.left, top: part.rect.top + tile.rect.top },
        };
        refine.push(placed);
        const inside = (d: Detection) => {
          const p = globalToTile(placed, size.width, size.height, d.x, d.y);
          return p.x >= 0 && p.x <= 1000 && p.y >= 0 && p.y <= 1000;
        };
        fallback.set(placed.index, result!.filter(inside));
      }
    } else {
      leaves.push(tile);
      if (result) found.push(...result);
    }
  });
  const refined = await mapPool(refine, CONCURRENCY, detectTile);
  refine.forEach((tile, i) => {
    if (refined[i]) {
      leaves.push(tile);
      found.push(...refined[i]!);
    } else {
      found.push(...(fallback.get(tile.index) ?? []));
    }
  });
  debug("tiles-final.json", { base: tiles.length, refined: refine.length });
  let stands = mergeDetections(found);

  // 3. Review each tile with rings around the stands found so far.
  if (imaging && options.review !== false) {
    const missing = missingNumbers(stands.map((s) => s.number), survey.numberRange);
    const reviews = await mapPool(leaves, CONCURRENCY, async (tile) => {
      const img = tileImages.get(tile.index);
      if (!img) return null;
      const rings = stands
        .map((s) => globalToTile(tile, size.width, size.height, s.x, s.y))
        .filter((p) => p.x >= 0 && p.x <= 1000 && p.y >= 0 && p.y <= 1000);
      try {
        const ringed = await imaging.drawRings(img.data, rings);
        debug(`review-${tile.index}.jpg`, ringed);
        const note =
          `${rings.length} rings are drawn on this tile.` +
          (missing.length ? ` Stand numbers not found anywhere yet: ${missing.slice(0, 40).join(", ")} (they may be on other tiles).` : "");
        return await withRetry(() =>
          ask(
            client,
            TileReviewSchema,
            REVIEW_PROMPT,
            [imageBlock(ringed, "image/jpeg"), { type: "text", text: `${surveySummary(survey, tile, size.width, size.height)}\n\n${note}` }],
            REVIEW_EFFORT,
          ),
        );
      } catch (err) {
        console.warn(`Review of tile ${tile.index} failed`, err);
        return null; // the first pass result stays
      }
    });

    const moved = new Set<Detection>();
    let added = 0;
    reviews.forEach((review: TileReview | null, i) => {
      if (!review) return;
      const tile = leaves[i];
      debug(`review-${tile.index}.json`, review);
      for (const m of review.missing) {
        const det = toDetection(m, tile, size.width, size.height);
        if (nearest(stands, det.x, det.y, 5)) continue; // already there
        stands.push(det);
        added++;
      }
      for (const w of review.wrong) {
        const g = tileToGlobal(tile, size.width, size.height, clamp(w.x), clamp(w.y));
        const hit = nearest(stands, g.x, g.y, 20);
        if (hit) hit.confidence = "low"; // flagged yellow in the app instead of silently dropped
      }
      for (const m of review.misplaced) {
        const from = tileToGlobal(tile, size.width, size.height, clamp(m.fromX), clamp(m.fromY));
        const to = tileToGlobal(tile, size.width, size.height, clamp(m.toX), clamp(m.toY));
        const hit = nearest(stands, from.x, from.y, 20);
        if (hit && !moved.has(hit) && distance(from, to) < 60) {
          hit.x = to.x;
          hit.y = to.y;
          moved.add(hit);
        }
      }
    });
    debug("review-summary.json", { added, moved: moved.size });
  }

  // Hints from single tiles: few, and only those that are useful for the organiser.
  warnings.push(...tileNotes.slice(0, 6));

  // Legend swatches are not stands.
  if (survey.legendBox) {
    const box = survey.legendBox;
    const before = stands.length;
    stands = stands.filter((s) => !insideBox(box, s.x, s.y));
    if (before > stands.length) {
      warnings.push(`${before - stands.length} Einträge im Bereich der Legende wurden nicht als Stände übernommen.`);
    }
  }

  // Use the plan's own stand list for stands without a name.
  const names = new Map(survey.standNames.map((n) => [n.number.trim().toLowerCase(), n.name]));
  for (const s of stands) {
    if (s.number && (!s.label || /^stand\b/i.test(s.label))) {
      s.label = names.get(s.number.toLowerCase()) ?? s.label;
    }
    if (!s.label) s.label = s.number ? `Stand ${s.number}` : "Stand";
  }

  // Signals for the organiser that something may be missing.
  const gaps = missingNumbers(stands.map((s) => s.number), survey.numberRange);
  if (gaps.length && gaps.length <= 30) {
    warnings.push(`Standnummern ohne erkannten Stand: ${gaps.join(", ")}. Bitte auf dem Plan prüfen und von Hand ergänzen.`);
  }
  const approx = survey.approxStandCount;
  if (approx && stands.length < approx * 0.75) {
    warnings.push(`Es wurden ${stands.length} Stände erkannt, im Plan sind etwa ${approx} zu sehen – vermutlich fehlen welche.`);
  } else if (approx && stands.length > approx * 1.4) {
    warnings.push(`Es wurden ${stands.length} Stände erkannt, im Plan sind nur etwa ${approx} zu sehen – bitte auf Doppelte prüfen.`);
  }

  const analysis: PlanAnalysis = {
    marketName: survey.marketName,
    locationHint: survey.locationHint,
    northArrowDegrees: survey.northArrowDegrees,
    stands: stands
      .sort((a, b) => a.y - b.y || a.x - b.x)
      .map((s) => ({
        label: s.label,
        number: s.number,
        category: s.category as PlanAnalysis["stands"][number]["category"],
        x: Math.round(clamp(s.x) * 10) / 10,
        y: Math.round(clamp(s.y) * 10) / 10,
        confidence: s.confidence,
      })),
    landmarks: survey.landmarks.map((l) => ({ ...l, x: clamp(l.x), y: clamp(l.y) })),
    warnings,
  };
  debug("analysis.json", analysis);
  return analysis;
}
