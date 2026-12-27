import assert from "node:assert/strict";
import { test } from "node:test";
import { afterLeaving, newCode, normalizeCode, normalizeName } from "./teams.js";

test("codes are six characters and survive normalizing", () => {
  for (let i = 0; i < 100; i++) {
    const code = newCode();
    assert.equal(normalizeCode(code), code);
  }
});

test("codes typed by hand are accepted, everything else is not", () => {
  assert.equal(normalizeCode(" k7q2xm "), "K7Q2XM");
  for (const bad of [undefined, null, 123456, "", "K7Q2X", "K7Q2XMM", "K7/2XM", { a: 1 }]) {
    assert.equal(normalizeCode(bad), null);
  }
});

test("team names are trimmed and limited", () => {
  assert.equal(normalizeName("  Glühwein-Crew "), "Glühwein-Crew");
  assert.equal(normalizeName("   "), null);
  assert.equal(normalizeName("x".repeat(61)), null);
  assert.equal(normalizeName(5), null);
});

test("leaving hands the lead over and ends empty teams", () => {
  assert.deepEqual(afterLeaving(["a", "b"], "a", "a"), { memberIds: ["b"], leaderId: "b" });
  assert.deepEqual(afterLeaving(["a", "b"], "a", "b"), { memberIds: ["a"], leaderId: "a" });
  assert.equal(afterLeaving(["a"], "a", "a"), null);
});
