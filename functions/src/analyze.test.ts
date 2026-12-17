import assert from "node:assert/strict";
import { test } from "node:test";
import type Anthropic from "@anthropic-ai/sdk";
import { analyzePlanImage } from "./analyze.js";
import type { Imaging } from "./imaging.js";
import { REVIEW_PROMPT, SURVEY_PROMPT, TILE_PROMPT } from "./prompt.js";
import type { PixelRect } from "./tiles.js";

const W = 2400;
const H = 1200;

/** Stands on the full plan, in pixels. Number 5 is missed by the first pass. */
const TRUTH = [
  { number: "1", x: 200, y: 200 },
  { number: "2", x: 700, y: 240 }, // in the overlap of two tiles
  { number: "3", x: 1200, y: 600 },
  { number: "4", x: 1750, y: 640 },
  { number: "5", x: 2100, y: 300 },
  { number: "6", x: 400, y: 1000 },
  { number: "7", x: 1500, y: 1000 },
];
const LEGEND_SWATCH = { number: null, x: 2300, y: 1150 };
const MISSED_BY_FIRST_PASS = "5";

const fakeImaging: Imaging = {
  size: async () => ({ width: W, height: H }),
  orient: async (img) => img,
  crop: async (_img, rect) => Buffer.from(JSON.stringify({ kind: "tile", rect })),
  drawRings: async (img, points) => Buffer.from(JSON.stringify({ ...JSON.parse(img.toString()), kind: "ringed", points })),
};

function fakeClient(calls: string[], truth = TRUTH, missedFirst: string | null = MISSED_BY_FIRST_PASS): Anthropic {
  const respond = (system: string, content: Array<Record<string, any>>) => {
    if (system === SURVEY_PROMPT) {
      calls.push("survey");
      return {
        marketName: "Testmarkt",
        locationHint: "Marktplatz, Teststadt",
        northArrowDegrees: null,
        markerStyle: "small coloured squares with numbers",
        legend: [{ marker: "red square", meaning: "Glühwein", category: "gluehwein" }],
        legendBox: { x0: 900, y0: 900, x1: 1000, y1: 1000 },
        standNames: [{ number: "3", name: "Waffelhaus", category: "food_sweet" }],
        numberRange: { min: 1, max: 7 },
        approxStandCount: 7,
        landmarks: [{ name: "Marktplatz", kind: "square", x: 500, y: 500 }],
        warnings: [],
      };
    }
    const image = content.find((c) => c.type === "image");
    const meta = JSON.parse(Buffer.from(image!.source.data, "base64").toString()) as {
      kind: string;
      rect: PixelRect;
      points?: Array<{ x: number; y: number }>;
    };
    const inTile = (s: { x: number; y: number }) =>
      s.x >= meta.rect.left && s.x < meta.rect.left + meta.rect.width && s.y >= meta.rect.top && s.y < meta.rect.top + meta.rect.height;
    const local = (s: { x: number; y: number }) => ({
      x: ((s.x - meta.rect.left) / meta.rect.width) * 1000,
      y: ((s.y - meta.rect.top) / meta.rect.height) * 1000,
    });
    const asStand = (s: { number: string | null; x: number; y: number }) => ({
      label: s.number ? `Stand ${s.number}` : "Stand",
      number: s.number,
      category: "other",
      ...local(s),
      confidence: "high",
    });
    if (system === TILE_PROMPT) {
      calls.push("tile");
      const found = [...truth, LEGEND_SWATCH].filter(inTile).filter((s) => s.number !== missedFirst);
      return { stands: found.map(asStand), notes: [] };
    }
    assert.equal(system, REVIEW_PROMPT);
    calls.push("review");
    const ringed = (meta.points ?? []).length;
    const missed = truth.filter(inTile).filter((s) => s.number === missedFirst);
    assert.ok(meta.kind === "ringed" && ringed >= 0);
    return { missing: missed.map(asStand), wrong: [], misplaced: [] };
  };
  return {
    beta: {
      messages: {
        stream: (p: { system: string; messages: Array<{ content: Array<Record<string, any>> }> }) => ({
          finalMessage: async () => ({ stop_reason: "end_turn", parsed_output: respond(p.system, p.messages[0].content) }),
        }),
      },
    },
  } as unknown as Anthropic;
}

test("tiled analysis merges tiles, recovers missed stands in the review and drops legend swatches", async () => {
  const calls: string[] = [];
  const result = await analyzePlanImage(fakeClient(calls), Buffer.from("x"), "image/jpeg", null, null, { imaging: fakeImaging });

  assert.equal(calls.filter((c) => c === "survey").length, 1);
  assert.ok(calls.filter((c) => c === "tile").length >= 6);
  assert.equal(calls.filter((c) => c === "review").length, calls.filter((c) => c === "tile").length);

  const numbers = result.stands.map((s) => s.number).sort();
  assert.deepEqual(numbers, ["1", "2", "3", "4", "5", "6", "7"], "every stand exactly once, no legend swatch");
  const stand3 = result.stands.find((s) => s.number === "3")!;
  assert.equal(stand3.label, "Waffelhaus", "name from the plan's stand list");
  assert.ok(Math.abs(stand3.x - (1200 / W) * 1000) < 0.2 && Math.abs(stand3.y - (600 / H) * 1000) < 0.2);
  assert.ok(result.warnings.some((w) => w.includes("Legende")));
  assert.equal(result.warnings.some((w) => w.includes("ohne erkannten Stand")), false);
  assert.equal(result.marketName, "Testmarkt");
});

test("without image support the plan is read as a single image", async () => {
  const calls: string[] = [];
  const client = fakeClient(calls);
  // The fake model cannot read a real image, so only check the call pattern.
  const original = (client as any).beta.messages.stream;
  (client as any).beta.messages.stream = (p: any) => {
    if (p.system === SURVEY_PROMPT) return original(p);
    calls.push(p.system === TILE_PROMPT ? "tile" : "review");
    return { finalMessage: async () => ({ stop_reason: "end_turn", parsed_output: { stands: [{ label: "A", number: null, category: "other", x: 250, y: 750, confidence: "high" }], notes: [] } }) };
  };
  const result = await analyzePlanImage(client, Buffer.from("x"), "image/png", null, null, { imaging: null });
  assert.deepEqual(calls, ["survey", "tile"]);
  assert.deepEqual([result.stands[0].x, result.stands[0].y], [250, 750]);
  assert.ok(result.warnings.some((w) => w.includes("vermutlich fehlen")));
});

test("dense tiles are read again in smaller parts", async () => {
  const dense = Array.from({ length: 48 }, (_, i) => ({ number: String(i + 1), x: 100 + (i % 8) * 90, y: 100 + Math.floor(i / 8) * 90 }));
  const calls: string[] = [];
  const result = await analyzePlanImage(fakeClient(calls, dense, null), Buffer.from("x"), "image/jpeg", null, null, { imaging: fakeImaging });
  assert.ok(calls.filter((c) => c === "tile").length > 6, "the dense tile is split");
  assert.equal(result.stands.length, 48);
  assert.equal(new Set(result.stands.map((s) => s.number)).size, 48);
});
