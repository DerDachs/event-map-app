import { randomInt } from "node:crypto";
import { FieldValue, getFirestore, type DocumentSnapshot, type Transaction } from "firebase-admin/firestore";
import { HttpsError, onCall, type CallableRequest } from "firebase-functions/v2/https";

/**
 * All changes to teams go through these functions. The app may only read the
 * teams the user belongs to (firestore.rules); whoever wants to join has to
 * know the code, which is checked here.
 */

const REGION = "europe-west3";
const CODE_CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
const CODE_LENGTH = 6;
const MAX_NAME_LENGTH = 60;

export function newCode(): string {
  return Array.from({ length: CODE_LENGTH }, () => CODE_CHARS[randomInt(CODE_CHARS.length)]).join("");
}

/** The code as stored, or null when the input cannot be a team code. */
export function normalizeCode(value: unknown): string | null {
  if (typeof value !== "string") return null;
  const code = value.trim().toUpperCase();
  return /^[A-Z0-9]{6}$/.test(code) ? code : null;
}

/** Team name without surrounding spaces, or null when empty or too long. */
export function normalizeName(value: unknown): string | null {
  if (typeof value !== "string") return null;
  const name = value.trim();
  return name.length > 0 && name.length <= MAX_NAME_LENGTH ? name : null;
}

/** Members and leader after `uid` has left; null when nobody is left. */
export function afterLeaving(
  members: string[],
  leaderId: string,
  uid: string,
): { memberIds: string[]; leaderId: string } | null {
  const memberIds = members.filter((id) => id !== uid);
  if (memberIds.length === 0) return null;
  return { memberIds, leaderId: memberIds.includes(leaderId) ? leaderId : memberIds[0] };
}

function requireUser(request: CallableRequest<unknown>): string {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError("unauthenticated", "Bitte zuerst anmelden.");
  return uid;
}

/** A document ID from the request; slashes would address another path. */
function requireId(value: unknown, field: string): string {
  if (typeof value !== "string" || value === "" || value.length > 128 || value.includes("/")) {
    throw new HttpsError("invalid-argument", `Ungültige Angabe: ${field}.`);
  }
  return value;
}

const input = (request: CallableRequest<unknown>) => (request.data ?? {}) as Record<string, unknown>;
const teams = () => getFirestore().collection("teams");
const memberIds = (team: DocumentSnapshot): string[] => team.get("memberIds") ?? [];

function requireMember(team: DocumentSnapshot, uid: string): void {
  // Same answer for "does not exist" and "not yours".
  if (!team.exists || !memberIds(team).includes(uid)) {
    throw new HttpsError("not-found", "Team nicht gefunden.");
  }
}

async function freeCode(tx: Transaction): Promise<string> {
  for (let attempt = 0; attempt < 10; attempt++) {
    const code = newCode();
    if ((await tx.get(teams().where("teamCode", "==", code).limit(1))).empty) return code;
  }
  throw new HttpsError("resource-exhausted", "Kein freier Team-Code gefunden.");
}

async function findByCode(value: unknown): Promise<DocumentSnapshot> {
  const code = normalizeCode(value);
  const found = code ? await teams().where("teamCode", "==", code).limit(1).get() : null;
  if (!found || found.empty) throw new HttpsError("not-found", "Kein Team mit diesem Code gefunden.");
  return found.docs[0];
}

export const createTeam = onCall({ region: REGION }, async (request) => {
  const uid = requireUser(request);
  const eventId = requireId(input(request).eventId, "eventId");
  const name = normalizeName(input(request).name);
  if (!name) throw new HttpsError("invalid-argument", "Bitte einen Teamnamen mit höchstens 60 Zeichen angeben.");

  const event = getFirestore().collection("events").doc(eventId);
  const team = teams().doc();
  await getFirestore().runTransaction(async (tx) => {
    if (!(await tx.get(event)).exists) throw new HttpsError("not-found", "Markt nicht gefunden.");
    const teamCode = await freeCode(tx);
    tx.set(team, {
      id: team.id,
      name,
      eventId,
      memberIds: [uid],
      leaderId: uid,
      teamCode,
      createdAt: FieldValue.serverTimestamp(),
    });
    tx.update(event, { teamIds: FieldValue.arrayUnion(team.id) });
  });
  return { teamId: team.id };
});

/** What an invitation shows before joining. No members, no positions. */
export const previewTeam = onCall({ region: REGION }, async (request) => {
  const uid = requireUser(request);
  const team = await findByCode(input(request).code);
  return {
    name: team.get("name") ?? "",
    eventId: team.get("eventId") ?? "",
    isMember: memberIds(team).includes(uid),
  };
});

export const joinTeam = onCall({ region: REGION }, async (request) => {
  const uid = requireUser(request);
  const eventId = requireId(input(request).eventId, "eventId");
  const found = await findByCode(input(request).code);
  return getFirestore().runTransaction(async (tx) => {
    const team = await tx.get(found.ref);
    // The code may have been renewed in the meantime.
    if (!team.exists || team.get("teamCode") !== found.get("teamCode")) {
      throw new HttpsError("not-found", "Kein Team mit diesem Code gefunden.");
    }
    if (team.get("eventId") !== eventId) {
      throw new HttpsError("failed-precondition", "Dieses Team gehört zu einem anderen Markt.");
    }
    tx.update(team.ref, { memberIds: FieldValue.arrayUnion(uid) });
    return { teamId: team.id, name: team.get("name") ?? "" };
  });
});

export const renewTeamCode = onCall({ region: REGION }, async (request) => {
  const uid = requireUser(request);
  const ref = teams().doc(requireId(input(request).teamId, "teamId"));
  return getFirestore().runTransaction(async (tx) => {
    requireMember(await tx.get(ref), uid);
    const teamCode = await freeCode(tx);
    tx.update(ref, { teamCode });
    return { teamCode };
  });
});

/** Leaves the team and removes the shared position; the last one deletes the team. */
export const leaveTeam = onCall({ region: REGION }, async (request) => {
  const uid = requireUser(request);
  const ref = teams().doc(requireId(input(request).teamId, "teamId"));
  await getFirestore().runTransaction(async (tx) => {
    const team = await tx.get(ref);
    requireMember(team, uid);
    const eventRef = getFirestore().collection("events").doc(String(team.get("eventId") || "-"));
    const event = await tx.get(eventRef);
    const locations = await tx.get(ref.collection("locations"));

    const left = afterLeaving(memberIds(team), team.get("leaderId") ?? "", uid);
    if (left) {
      tx.update(ref, left);
      tx.delete(ref.collection("locations").doc(uid));
      return;
    }
    for (const location of locations.docs) tx.delete(location.ref);
    tx.delete(ref);
    if (event.exists) tx.update(eventRef, { teamIds: FieldValue.arrayRemove(ref.id) });
  });
  return { ok: true };
});

/** Name and avatar of the members. Email and age stay in the profile. */
export const teamMembers = onCall({ region: REGION }, async (request) => {
  const uid = requireUser(request);
  const team = await teams().doc(requireId(input(request).teamId, "teamId")).get();
  requireMember(team, uid);
  const refs = memberIds(team).map((id) => getFirestore().collection("profiles").doc(id));
  const profiles = await getFirestore().getAll(...refs);
  return {
    members: profiles
      .filter((p) => p.exists)
      .map((p) => ({ uid: p.id, name: p.get("name") ?? null, profilePicture: p.get("profilePicture") ?? null })),
  };
});
