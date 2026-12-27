// Runs against the Firestore emulator: the access rules for teams, profiles
// and events, and the team functions that change what the app may only read.
//   npm ci --prefix functions && npm run build --prefix functions
//   npm ci --prefix test-firestore
//   npx firebase-tools emulators:exec --only firestore --project demo-market-mate "npm test --prefix test-firestore"
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { after, before, beforeEach, test } from "node:test";
import { assertFails, assertSucceeds, initializeTestEnvironment } from "@firebase/rules-unit-testing";
import {
  arrayRemove, arrayUnion, collection, deleteDoc, doc, getDoc, getDocs, limit, query, serverTimestamp, setDoc,
  Timestamp, updateDoc, where,
} from "firebase/firestore";

process.env.GCLOUD_PROJECT ??= "demo-market-mate";
const functions = await import("../functions/lib/index.js");

let env;
const db = (uid) => env.authenticatedContext(uid).firestore();
const call = (name, uid, data) => functions[name].run({ data, auth: uid ? { uid, token: {} } : undefined });
const code = (expected) => (e) => e.code === expected;
const read = async (path) => {
  let data;
  await env.withSecurityRulesDisabled(async (c) => {
    data = (await getDoc(doc(c.firestore(), path))).data();
  });
  return data;
};
const position = { lat: 1, lng: 2, name: "x", avatar: null, updatedAt: serverTimestamp(), sharingUntil: Timestamp.now() };

before(async () => {
  env = await initializeTestEnvironment({
    projectId: process.env.GCLOUD_PROJECT,
    firestore: { rules: readFileSync(new URL("../firestore.rules", import.meta.url), "utf8") },
  });
});
after(() => env.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (c) => {
    const f = c.firestore();
    await setDoc(doc(f, "events/market"), { name: "Markt", participants: ["ben"], teamIds: ["t1"] });
    await setDoc(doc(f, "events/other"), { name: "Anderer", participants: [], teamIds: [] });
    await setDoc(doc(f, "teams/t1"), {
      id: "t1", name: "Crew", eventId: "market", memberIds: ["lena", "jonas"], leaderId: "lena", teamCode: "K7Q2XM",
    });
    await setDoc(doc(f, "teams/t1/locations/lena"), position);
    for (const uid of ["lena", "jonas", "eve"]) {
      await setDoc(doc(f, `profiles/${uid}`), { name: uid, email: `${uid}@example.org`, age: 30, role: "user" });
    }
    await setDoc(doc(f, "profiles/admin"), { name: "admin", email: "a@example.org", role: "admin" });
  });
});

test("members read their team the way the app asks for it", async () => {
  const mine = query(
    collection(db("lena"), "teams"), where("eventId", "==", "market"), where("memberIds", "array-contains", "lena"), limit(1));
  assert.equal((await assertSucceeds(getDocs(mine))).size, 1);
  await assertSucceeds(getDocs(collection(db("lena"), "teams/t1/locations")));
});

test("outsiders neither read teams nor find them by code", async () => {
  await assertFails(getDoc(doc(db("eve"), "teams/t1")));
  await assertFails(getDocs(collection(db("eve"), "teams")));
  await assertFails(getDocs(query(collection(db("eve"), "teams"), where("teamCode", "==", "K7Q2XM"), limit(1))));
  await assertFails(getDocs(collection(db("eve"), "teams/t1/locations")));
});

test("nobody writes teams directly", async () => {
  await assertFails(updateDoc(doc(db("eve"), "teams/t1"), { memberIds: arrayUnion("eve") }));
  await assertFails(updateDoc(doc(db("lena"), "teams/t1"), { memberIds: arrayRemove("jonas") }));
  await assertFails(deleteDoc(doc(db("lena"), "teams/t1")));
  await assertFails(setDoc(doc(db("eve"), "teams/new"), { memberIds: ["eve"] }));
});

test("members write only their own position", async () => {
  await assertSucceeds(setDoc(doc(db("jonas"), "teams/t1/locations/jonas"), position));
  await assertFails(setDoc(doc(db("jonas"), "teams/t1/locations/lena"), position));
  await assertFails(setDoc(doc(db("eve"), "teams/t1/locations/eve"), position));
});

test("profiles are private, admins excepted", async () => {
  await assertSucceeds(getDoc(doc(db("lena"), "profiles/lena")));
  await assertSucceeds(getDoc(doc(db("newcomer"), "profiles/newcomer")));
  await assertSucceeds(getDoc(doc(db("admin"), "profiles/lena")));
  await assertFails(getDoc(doc(db("jonas"), "profiles/lena")));
  await assertFails(getDocs(collection(db("eve"), "profiles")));
});

test("visitors join and leave events only for themselves", async () => {
  await assertSucceeds(updateDoc(doc(db("eve"), "events/market"), { participants: arrayUnion("eve") }));
  await assertSucceeds(updateDoc(doc(db("eve"), "events/market"), { participants: arrayRemove("eve") }));
  await assertFails(updateDoc(doc(db("eve"), "events/market"), { participants: arrayRemove("ben") }));
  await assertFails(updateDoc(doc(db("eve"), "events/market"), { participants: [] }));
  await assertFails(updateDoc(doc(db("eve"), "events/market"), { teamIds: [] }));
});

test("joining needs the right code and market", async () => {
  await assert.rejects(call("joinTeam", null, { code: "K7Q2XM", eventId: "market" }), code("unauthenticated"));
  await assert.rejects(call("joinTeam", "eve", { code: "AAAAAA", eventId: "market" }), code("not-found"));
  await assert.rejects(call("joinTeam", "eve", { code: "K7Q2XM", eventId: "other" }), code("failed-precondition"));
  assert.equal((await call("joinTeam", "eve", { code: "k7q2xm", eventId: "market" })).name, "Crew");
  assert.deepEqual((await read("teams/t1")).memberIds, ["lena", "jonas", "eve"]);
  await assertSucceeds(getDoc(doc(db("eve"), "teams/t1")));
});

test("a preview shows no members", async () => {
  assert.deepEqual(await call("previewTeam", "eve", { code: "K7Q2XM" }), { name: "Crew", eventId: "market", isMember: false });
});

test("members get names and avatars, never email or age", async () => {
  const { members } = await call("teamMembers", "jonas", { teamId: "t1" });
  assert.deepEqual(members.map((m) => Object.keys(m).sort()), [["name", "profilePicture", "uid"], ["name", "profilePicture", "uid"]]);
  await assert.rejects(call("teamMembers", "eve", { teamId: "t1" }), code("not-found"));
});

test("creating a team links it to the market", async () => {
  const { teamId } = await call("createTeam", "eve", { eventId: "market", name: " Neue " });
  const team = await read(`teams/${teamId}`);
  assert.equal(team.name, "Neue");
  assert.deepEqual(team.memberIds, ["eve"]);
  assert.deepEqual((await read("events/market")).teamIds, ["t1", teamId]);
  await assert.rejects(call("createTeam", "eve", { eventId: "missing", name: "x" }), code("not-found"));
});

test("only members renew the code, and the old one stops working", async () => {
  await assert.rejects(call("renewTeamCode", "eve", { teamId: "t1" }), code("not-found"));
  const { teamCode } = await call("renewTeamCode", "jonas", { teamId: "t1" });
  assert.notEqual(teamCode, "K7Q2XM");
  await assert.rejects(call("joinTeam", "eve", { code: "K7Q2XM", eventId: "market" }), code("not-found"));
});

test("leaving removes the position, hands over the lead and cleans up", async () => {
  await call("leaveTeam", "lena", { teamId: "t1" });
  assert.equal((await read("teams/t1")).leaderId, "jonas");
  assert.equal(await read("teams/t1/locations/lena"), undefined);
  await call("leaveTeam", "jonas", { teamId: "t1" });
  assert.equal(await read("teams/t1"), undefined);
  assert.deepEqual((await read("events/market")).teamIds, []);
});
