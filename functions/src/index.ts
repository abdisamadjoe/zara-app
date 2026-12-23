import { initializeApp } from "firebase-admin/app";
import { getFirestore, FieldValue, Timestamp, DocumentData } from "firebase-admin/firestore";
import { getMessaging } from "firebase-admin/messaging";
import { setGlobalOptions, logger } from "firebase-functions";
import { onDocumentCreated, onDocumentUpdated } from "firebase-functions/v2/firestore";
import { onCall, HttpsError } from "firebase-functions/v2/https";
import { onSchedule } from "firebase-functions/v2/scheduler";

import { FIRST_ORDER_NUMBER, REGION, TIME_ZONE, dayKey } from "./config";
import { adminTargets, notifyUsers, removeTokens, userTarget } from "./notify";
import {
  CartLine,
  FoodPriceInfo,
  OfferInfo,
  cleanCode,
  cleanQty,
  formatMoney,
  lineKey,
  priceOrder,
  readOptions,
  unitPrice,
} from "./pricing";

initializeApp();
setGlobalOptions({ region: REGION, maxInstances: 10 });

const db = getFirestore();
const inc = (n: number) => FieldValue.increment(n);

const STATUS_MESSAGES: Record<string, string> = {
  preparing: "is being prepared",
  on_the_way: "is on the way",
  delivered: "was delivered",
  cancelled: "was cancelled",
};

function toDate(v: unknown): Date {
  return v instanceof Timestamp ? v.toDate() : new Date(0);
}

/**
 * Re-prices a new order from the live menu, assigns its sequential number,
 * updates stats and tells the admins. Orders that break a rule are cancelled with a reason.
 */
export const onOrderCreated = onDocumentCreated("orders/{orderId}", async (event) => {
  const snap = event.data;
  if (!snap) return;
  const order = snap.data();
  const orderRef = snap.ref;
  const now = new Date();

  const rawItems = (Array.isArray(order.items) ? order.items : []) as DocumentData[];
  const foodIds = [...new Set(rawItems.map((i) => String(i.foodId ?? "")).filter(Boolean))];

  const [settingsSnap, userSnap, offersSnap, foodSnaps] = await Promise.all([
    db.doc("settings/restaurant").get(),
    db.doc(`users/${order.userId}`).get(),
    db.collection("offers").where("isActive", "==", true).get(),
    foodIds.length ? db.getAll(...foodIds.map((id) => db.doc(`foods/${id}`))) : Promise.resolve([]),
  ]);

  const settings = settingsSnap.data() ?? {};
  const currency = String(settings.currency ?? "USD");
  const foods = new Map(foodSnaps.filter((s) => s.exists).map((s) => [s.id, s.data()!]));
  const offers: OfferInfo[] = offersSnap.docs.map((d) => ({
    discountPercent: Number(d.get("discountPercent") ?? 0),
    foodIds: (d.get("foodIds") as string[] | undefined) ?? [],
    categoryId: d.get("categoryId") ?? null,
    code: cleanCode(d.get("code")),
    isActive: d.get("isActive") !== false,
    startsAt: toDate(d.get("startsAt")),
    endsAt: toDate(d.get("endsAt")),
  }));

  let reason: string | null = null;
  if (!settingsSnap.exists || settings.isOpen !== true) reason = "The restaurant is closed right now.";
  else if (!userSnap.exists || userSnap.get("isBlocked") === true) reason = "This account cannot place orders.";
  else if (rawItems.length === 0) reason = "The order had no items.";

  // Merge repeated lines and price every one from the menu, never from the client.
  const wanted = new Map<string, { id: string; size: string; extras: string[]; qty: number }>();
  for (const i of rawItems) {
    const id = String(i.foodId ?? "");
    const size = typeof i.size === "string" ? i.size : "";
    const extras = [
      ...new Set((Array.isArray(i.extras) ? i.extras : []).filter((e: unknown): e is string => typeof e === "string")),
    ];
    const key = lineKey(id, size, extras);
    const seen = wanted.get(key);
    wanted.set(key, { id, size, extras, qty: cleanQty((seen?.qty ?? 0) + cleanQty(i.qty)) });
  }
  const lines: CartLine[] = [];
  const items: DocumentData[] = [];
  for (const { id, size, extras, qty } of wanted.values()) {
    const f = foods.get(id);
    if (!f || f.isAvailable === false) {
      reason ??= `${f?.name ?? "A dish in your order"} is no longer available.`;
      continue;
    }
    const food: FoodPriceInfo = {
      id,
      price: Number(f.price ?? 0),
      discountPrice: f.discountPrice == null ? null : Number(f.discountPrice),
      categoryId: String(f.categoryId ?? ""),
      sizes: readOptions(f.sizes),
      extras: readOptions(f.extras),
    };
    const unit = unitPrice(food, size, extras);
    if (unit == null) {
      reason ??= `${String(f.name ?? "A dish")} no longer comes the way you chose it. Please order it again.`;
      continue;
    }
    lines.push({ food, unitPrice: unit, qty });
    items.push({
      foodId: id,
      name: String(f.name ?? ""),
      price: unit,
      qty,
      size,
      extras,
      imageUrl: String(f.imageUrl ?? ""),
    });
  }

  const promoCode = cleanCode(order.promoCode);
  const fees = {
    deliveryFee: Number(settings.deliveryFee ?? 0),
    freeDeliveryFrom: Number(settings.freeDeliveryFrom ?? 0),
    serviceFee: Number(settings.serviceFee ?? 0),
  };
  const totals = priceOrder(lines, offers, fees, now, promoCode);
  const minOrder = Number(settings.minOrder ?? 0);
  if (!reason && minOrder > 0 && totals.subtotal - totals.discount < minOrder) {
    reason = `The minimum order is ${formatMoney(minOrder, currency)}.`;
  }

  const result = await db.runTransaction(async (tx) => {
    const current = await tx.get(orderRef);
    if (!current.exists || current.get("orderNumber") != null) return null; // already handled (retry)
    const summaryRef = db.doc("stats/summary");
    const summary = await tx.get(summaryRef);
    const orderNumber = Number(summary.get("lastOrderNumber") ?? FIRST_ORDER_NUMBER) + 1;

    // The customer may have cancelled already; keep that, and put "placed" first in the history.
    const existing = ((current.get("statusHistory") as DocumentData[] | undefined) ?? []).filter(
      (h) => h.status !== "placed",
    );
    const createdAt = current.get("createdAt") instanceof Timestamp ? current.get("createdAt") : Timestamp.now();
    const alreadyCancelled = current.get("status") === "cancelled";

    tx.update(orderRef, {
      orderNumber,
      items,
      subtotal: totals.subtotal,
      discount: totals.discount,
      deliveryFee: totals.deliveryFee,
      serviceFee: totals.serviceFee,
      promoCode,
      total: totals.total,
      paymentMethod: "cash",
      statusHistory: [{ status: "placed", at: createdAt }, ...existing],
      ...(reason && !alreadyCancelled ? { status: "cancelled", cancelReason: reason } : {}),
    });
    tx.set(
      summaryRef,
      {
        lastOrderNumber: orderNumber,
        totalOrders: inc(1),
        ordersByStatus: { placed: inc(1) },
        updatedAt: FieldValue.serverTimestamp(),
      },
      { merge: true },
    );
    tx.set(db.doc(`stats/daily_${dayKey(now)}`), { orders: inc(1) }, { merge: true });
    if (userSnap.exists) tx.update(userSnap.ref, { orderCount: inc(1) });
    return { orderNumber, rejected: !!reason || alreadyCancelled };
  });

  if (!result) return;
  if (result.rejected) {
    logger.info(`Order ${orderRef.id} #${result.orderNumber} not accepted: ${reason ?? "cancelled by customer"}`);
    return;
  }
  await notifyUsers(
    await adminTargets(),
    `New order #${result.orderNumber}`,
    `${order.customerName ?? "A customer"}, ${formatMoney(totals.total, currency)}`,
    { type: "order", orderId: orderRef.id },
  );
});

/** Records each status change, keeps the stats right and tells the customer. */
export const onOrderStatusChanged = onDocumentUpdated("orders/{orderId}", async (event) => {
  const before = event.data?.before.data();
  const after = event.data?.after.data();
  if (!before || !after || before.status === after.status) return;
  const orderRef = event.data!.after.ref;
  const from = String(before.status);
  const to = String(after.status);
  const now = new Date();

  const changed = await db.runTransaction(async (tx) => {
    const current = await tx.get(orderRef);
    const history = (current.get("statusHistory") as DocumentData[] | undefined) ?? [];
    if (history.length > 0 && history[history.length - 1].status === to) return false; // retry
    if (current.get("status") !== to) return false; // superseded by a later change

    tx.update(orderRef, { statusHistory: FieldValue.arrayUnion({ status: to, at: Timestamp.now() }) });

    const summary: DocumentData = {
      ordersByStatus: { [from]: inc(-1), [to]: inc(1) },
      updatedAt: FieldValue.serverTimestamp(),
    };
    if (to === "delivered") {
      const total = Number(after.total ?? 0);
      summary.totalSales = inc(total);
      // One dish can be on several lines, each with its own size and extras.
      const sold = new Map<string, { name: string; qty: number; sales: number }>();
      for (const i of (after.items ?? []) as DocumentData[]) {
        const qty = Number(i.qty ?? 0);
        const dish = sold.get(String(i.foodId)) ?? { name: String(i.name ?? ""), qty: 0, sales: 0 };
        dish.qty += qty;
        dish.sales += Number(i.price ?? 0) * qty;
        sold.set(String(i.foodId), dish);
      }
      const itemStats: DocumentData = {};
      for (const [id, d] of sold) itemStats[id] = { name: d.name, qty: inc(d.qty), sales: inc(d.sales) };
      tx.set(db.doc(`stats/daily_${dayKey(now)}`), { sales: inc(total), items: itemStats }, { merge: true });
    }
    tx.set(db.doc("stats/summary"), summary, { merge: true });
    return true;
  });

  const message = STATUS_MESSAGES[to];
  if (!changed || !message || after.orderNumber == null) return;
  const body =
    to === "cancelled" && after.cancelReason ? String(after.cancelReason) : "Tap to see your order.";
  await notifyUsers(await userTarget(String(after.userId)), `Order #${after.orderNumber} ${message}`, body, {
    type: "order",
    orderId: orderRef.id,
  });
});

/** Counts customers for the dashboard. Runs when the app creates the user's document. */
export const onUserCreated = onDocumentCreated("users/{uid}", async (event) => {
  if (event.data?.get("role") !== "customer") return;
  await db.doc("stats/summary").set(
    { totalCustomers: inc(1), updatedAt: FieldValue.serverTimestamp() },
    { merge: true },
  );
});

/** Admin-only: promote a user to admin, or demote back to customer. */
export const setAdminRole = onCall<{ uid?: string; admin?: boolean }>(async (request) => {
  const caller = request.auth?.uid;
  if (!caller) throw new HttpsError("unauthenticated", "Sign in first.");
  const callerDoc = await db.doc(`users/${caller}`).get();
  if (callerDoc.get("role") !== "admin") throw new HttpsError("permission-denied", "Only admins can change roles.");

  const { uid, admin } = request.data ?? {};
  if (typeof uid !== "string" || typeof admin !== "boolean") {
    throw new HttpsError("invalid-argument", "Send { uid, admin }.");
  }
  if (uid === caller && !admin) throw new HttpsError("failed-precondition", "You cannot remove your own admin role.");

  const target = db.doc(`users/${uid}`);
  if (!(await target.get()).exists) throw new HttpsError("not-found", "No such user.");
  await target.update({ role: admin ? "admin" : "customer" });
  logger.info(`${caller} set ${uid} admin=${admin}`);
  return { ok: true };
});

/** Weekly: dry-run a message to every saved token and remove the ones FCM no longer accepts. */
export const cleanupTokens = onSchedule({ schedule: "every monday 03:00", timeZone: TIME_ZONE }, async () => {
  const users = await db.collection("users").get();
  let removed = 0;
  for (const doc of users.docs) {
    const tokens = (doc.get("fcmTokens") as string[] | undefined) ?? [];
    if (tokens.length === 0) continue;
    const res = await getMessaging().sendEach(
      tokens.map((token) => ({ token, data: { type: "ping" } })),
      true,
    );
    const dead = tokens.filter((_, i) => {
      const code = res.responses[i].error?.code;
      return code === "messaging/registration-token-not-registered" || code === "messaging/invalid-registration-token";
    });
    if (dead.length) {
      await removeTokens(new Map([[doc.id, dead]]));
      removed += dead.length;
    }
  }
  logger.info(`cleanupTokens: removed ${removed} dead tokens`);
});
