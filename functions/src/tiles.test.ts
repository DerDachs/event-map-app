import assert from "node:assert/strict";
import { test } from "node:test";
import {
  type Detection,
  globalToTile,
  insideBox,
  isTileNoise,
  mergeDetections,
  missingNumbers,
  planTiles,
  tileToGlobal,
} from "./tiles.js";

test("a small image stays one tile", () => {
  const tiles = planTiles(800, 600);
  assert.equal(tiles.length, 1);
  assert.deepEqual(tiles[0].rect, { left: 0, top: 0, width: 800, height: 600 });
});

test("tiles cover the whole image and overlap", () => {
  for (const [w, h] of [
    [2600, 1800],
    [1800, 2600],
    [5000, 3000],
    [1000, 4000],
  ]) {
    const tiles = planTiles(w, h);
    assert.ok(tiles.length > 1 && tiles.length <= 16);
    const covered = new Uint8Array(Math.ceil(w / 10) * Math.ceil(h / 10));
    for (const t of tiles) {
      assert.ok(t.rect.left >= 0 && t.rect.top >= 0);
      assert.ok(t.rect.left + t.rect.width <= w && t.rect.top + t.rect.height <= h);
      assert.ok(t.rect.width > 0 && t.rect.height > 0);
      for (let y = t.rect.top; y < t.rect.top + t.rect.height; y += 10)
        for (let x = t.rect.left; x < t.rect.left + t.rect.width; x += 10)
          covered[Math.floor(y / 10) * Math.ceil(w / 10) + Math.floor(x / 10)] = 1;
    }
    for (let y = 0; y < h; y += 10)
      for (let x = 0; x < w; x += 10) assert.equal(covered[Math.floor(y / 10) * Math.ceil(w / 10) + Math.floor(x / 10)], 1);
    // neighbours in a row overlap
    const row = tiles.filter((t) => t.row === 0);
    for (let i = 1; i < row.length; i++) assert.ok(row[i].rect.left < row[i - 1].rect.left + row[i - 1].rect.width);
  }
});

test("tile and global coordinates convert both ways", () => {
  const [, tile] = planTiles(2600, 1800);
  const g = tileToGlobal(tile, 2600, 1800, 250, 500);
  const back = globalToTile(tile, 2600, 1800, g.x, g.y);
  assert.ok(Math.abs(back.x - 250) < 1e-9 && Math.abs(back.y - 500) < 1e-9);
  assert.deepEqual(tileToGlobal(planTiles(2600, 1800)[0], 2600, 1800, 0, 0), { x: 0, y: 0 });
});

const det = (over: Partial<Detection>): Detection => ({
  label: "Stand",
  number: null,
  category: "other",
  x: 100,
  y: 100,
  confidence: "medium",
  tiles: [0],
  edgeDistance: 200,
  ...over,
});

test("merge joins the same stand seen by two tiles", () => {
  const merged = mergeDetections([
    det({ x: 500, y: 300, tiles: [0], edgeDistance: 20, label: "Stand" }),
    det({ x: 503, y: 302, tiles: [1], edgeDistance: 300, label: "Crêpes Marie", number: "7" }),
  ]);
  assert.equal(merged.length, 1);
  assert.equal(merged[0].label, "Crêpes Marie");
  assert.equal(merged[0].number, "7");
  assert.equal(merged[0].x, 503); // the more central view wins
  assert.deepEqual(merged[0].tiles.sort(), [0, 1]);
});

test("merge never joins neighbours of the same tile", () => {
  const merged = mergeDetections([det({ x: 100, y: 100 }), det({ x: 106, y: 100 }), det({ x: 112, y: 100 })]);
  assert.equal(merged.length, 3);
});

test("merge keeps close stands with different numbers apart", () => {
  const merged = mergeDetections([
    det({ x: 100, y: 100, number: "4", tiles: [0] }),
    det({ x: 104, y: 100, number: "5", tiles: [1] }),
  ]);
  assert.equal(merged.length, 2);
});

test("missingNumbers finds gaps in a numbering", () => {
  const found = ["1", "2", "3", "5", "6", "7", "8", "9", "10", null];
  assert.deepEqual(missingNumbers(found), [4]);
  assert.deepEqual(missingNumbers(["1", "2"], { min: 1, max: 4 }), [3, 4]);
  assert.deepEqual(missingNumbers(["1", "2", "3"]), []); // too few to trust
  assert.deepEqual(missingNumbers(["A1", "B2", "C3", "D4", "E5", "F6", "G7", "H8"]), []);
  assert.deepEqual(missingNumbers(["1", "40", "80", "81", "82", "83", "90", "99"]), []); // sparse: not a plain sequence
});

test("insideBox works with either corner order", () => {
  assert.equal(insideBox({ x0: 800, y0: 900, x1: 1000, y1: 1000 }, 900, 950), true);
  assert.equal(insideBox({ x0: 1000, y0: 1000, x1: 800, y1: 900 }, 900, 950), true);
  assert.equal(insideBox({ x0: 800, y0: 900, x1: 1000, y1: 1000 }, 500, 500), false);
});

test("tile notes about the crop itself are dropped", () => {
  assert.equal(isTileNoise("In diesem Ausschnitt sind keine Stände eingezeichnet."), true);
  assert.equal(isTileNoise("Das Kamerasymbol wurde nicht als Stand erfasst."), true);
  assert.equal(isTileNoise("Am unteren Kachelrand sind angeschnittene Stände zu sehen."), true);
  assert.equal(isTileNoise("Roter Block: Farbe nicht in der Legende – Kategorie prüfen."), false);
});
