const { onCall, HttpsError } = require("firebase-functions/v2/https");
const { initializeApp } = require("firebase-admin/app");
const { getFirestore, FieldValue } = require("firebase-admin/firestore");

initializeApp();

const db = getFirestore();
const halfHour = 30 * 60 * 1000;

exports.changeGroupSession = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Sign in first.");
  }

  const uid = request.auth.uid;
  const { groupId, action, sessionId, startMs } = request.data ?? {};

  if (typeof groupId !== "string" || !/^[a-zA-Z0-9_-]{1,80}$/.test(groupId)) {
    throw new HttpsError("invalid-argument", "Choose a valid study group.");
  }

  if (!["propose", "accept", "revise"].includes(action)) {
    throw new HttpsError("invalid-argument", "Choose a valid session action.");
  }

  if (action !== "propose" &&
      (typeof sessionId !== "string" || !/^[a-zA-Z0-9_-]{1,80}$/.test(sessionId))) {
    throw new HttpsError("invalid-argument", "Choose a valid session.");
  }

  if (action !== "accept" &&
      (!Number.isSafeInteger(startMs) ||
        startMs <= Date.now() ||
        startMs % halfHour !== 0)) {
    throw new HttpsError(
      "invalid-argument",
      "Choose a future time on the hour or half hour.",
    );
  }

  const groupRef = db.collection("groups").doc(groupId);
  const scheduleRef = groupRef.collection("schedule").doc("current");
  const newSessionId = groupRef.collection("schedule").doc().id;

  return db.runTransaction(async (transaction) => {
    const group = (await transaction.get(groupRef)).data();

    if (!group?.memberIds.includes(uid)) {
      throw new HttpsError("permission-denied", "Group membership is required.");
    }

    const schedule = (await transaction.get(scheduleRef)).data();
    const now = Date.now();
    const sessions = (schedule?.sessions ?? []).filter((item) => item.startMs > now);
    const session = sessions.find((item) => item.id === sessionId);

    if (action !== "propose" && !session) {
      throw new HttpsError("not-found", "That session no longer exists.");
    }

    if (action === "accept") {
      if (session.acceptedIds.includes(uid)) return { action, sessionId };
      session.acceptedIds.push(uid);
    } else {
      if (action === "revise" &&
          session.proposedBy !== uid && group.ownerId !== uid) {
        throw new HttpsError(
          "permission-denied",
          "Only the proposer or group owner can revise this session.",
        );
      }

      const overlaps = sessions.some((item) =>
        item.id !== session?.id &&
        startMs < item.startMs + halfHour &&
        item.startMs < startMs + halfHour,
      );

      if (overlaps) {
        throw new HttpsError("already-exists", "That time overlaps another session.");
      }

      if (action === "propose") {
        if (sessions.length >= 50) {
          throw new HttpsError("resource-exhausted", "This group has 50 upcoming sessions.");
        }
        sessions.push({
          id: newSessionId,
          startMs,
          proposedBy: uid,
          acceptedIds: [uid],
        });
      } else {
        session.startMs = startMs;
        session.acceptedIds = [uid];
      }
    }

    sessions.sort((a, b) => a.startMs - b.startMs);
    transaction.set(scheduleRef, {
      sessions,
      lastAction: action,
      updatedAt: FieldValue.serverTimestamp(),
    });

    return { action, sessionId: session?.id ?? newSessionId };
  });
});

exports.changeGroupFocusTimer = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Sign in first.");
  }

  const { groupId, action } = request.data ?? {};
  if (typeof groupId !== "string" ||
      !/^[a-zA-Z0-9_-]{1,80}$/.test(groupId) ||
      !["start", "pause", "resume"].includes(action)) {
    throw new HttpsError("invalid-argument", "Choose a valid timer action.");
  }

  const groupRef = db.collection("groups").doc(groupId);
  const timerRef = groupRef.collection("schedule").doc("focusTimer");

  await db.runTransaction(async (transaction) => {
    const group = (await transaction.get(groupRef)).data();
    const uid = request.auth.uid;
    if (group?.ownerId !== uid || !group.memberIds.includes(uid)) {
      throw new HttpsError("permission-denied", "Only the group owner can control the timer.");
    }

    const timer = (await transaction.get(timerRef)).data();
    const now = Date.now();
    const running = (timer?.endsAtMs ?? 0) > now;
    const pausedMs = timer?.pausedMs ?? 0;

    if (action === "start" && !running && pausedMs === 0) {
      transaction.set(timerRef, { endsAtMs: now + 120000, pausedMs: 0 });
    } else if (action === "pause" && running) {
      transaction.set(timerRef, { endsAtMs: 0, pausedMs: timer.endsAtMs - now });
    } else if (action === "resume" && pausedMs > 0) {
      transaction.set(timerRef, { endsAtMs: now + pausedMs, pausedMs: 0 });
    } else {
      throw new HttpsError("failed-precondition", "The timer state changed. Try again.");
    }
  });

  return { action };
});
