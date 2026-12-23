import { getFirestore, FieldValue } from "firebase-admin/firestore";
import { getMessaging } from "firebase-admin/messaging";
import { logger } from "firebase-functions";

import { ANDROID_CHANNEL_ID } from "./config";

const DEAD_TOKEN_CODES = new Set([
  "messaging/registration-token-not-registered",
  "messaging/invalid-registration-token",
  "messaging/invalid-argument",
]);

/** Sends one notification to every device of the given users, and drops tokens FCM rejects. */
export async function notifyUsers(
  users: { uid: string; tokens: string[] }[],
  title: string,
  body: string,
  data: Record<string, string>,
): Promise<void> {
  const targets = users.flatMap((u) => u.tokens.map((token) => ({ uid: u.uid, token })));
  if (targets.length === 0) return;

  for (let i = 0; i < targets.length; i += 500) {
    const chunk = targets.slice(i, i + 500);
    const res = await getMessaging().sendEachForMulticast({
      tokens: chunk.map((t) => t.token),
      notification: { title, body },
      data,
      android: {
        priority: "high",
        notification: { channelId: ANDROID_CHANNEL_ID, sound: "default" },
      },
      apns: { payload: { aps: { sound: "default" } } },
    });

    const dead = new Map<string, string[]>();
    res.responses.forEach((r, idx) => {
      const code = r.error?.code;
      if (code && DEAD_TOKEN_CODES.has(code)) {
        const t = chunk[idx];
        dead.set(t.uid, [...(dead.get(t.uid) ?? []), t.token]);
      }
    });
    await removeTokens(dead);
    if (res.failureCount > 0) logger.info(`Push: ${res.successCount} sent, ${res.failureCount} failed`);
  }
}

export async function removeTokens(dead: Map<string, string[]>): Promise<void> {
  const db = getFirestore();
  await Promise.all(
    [...dead.entries()].map(([uid, tokens]) =>
      db.doc(`users/${uid}`).update({ fcmTokens: FieldValue.arrayRemove(...tokens) }),
    ),
  );
}

export async function adminTargets(): Promise<{ uid: string; tokens: string[] }[]> {
  const snap = await getFirestore().collection("users").where("role", "==", "admin").get();
  return snap.docs.map((d) => ({ uid: d.id, tokens: (d.get("fcmTokens") as string[] | undefined) ?? [] }));
}

export async function userTarget(uid: string): Promise<{ uid: string; tokens: string[] }[]> {
  const doc = await getFirestore().doc(`users/${uid}`).get();
  return doc.exists ? [{ uid, tokens: (doc.get("fcmTokens") as string[] | undefined) ?? [] }] : [];
}
