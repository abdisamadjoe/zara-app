import { test } from "node:test";
import assert from "node:assert/strict";

import { basePrice, cleanCode, cleanQty, lineKey, offerPercent, priceOrder, readOptions, unitPrice } from "./pricing";

const now = new Date("2026-12-21T12:00:00Z");
const burger = { id: "burger", price: 1000, categoryId: "mains" };
const pizza = {
  id: "pizza",
  price: 820,
  categoryId: "pizza",
  sizes: [
    { name: "Regular", adds: 0 },
    { name: "Large", adds: 200 },
  ],
  extras: [
    { name: "Cheese", adds: 100 },
    { name: "Bacon", adds: 150 },
  ],
};
const fees = { deliveryFee: 150, freeDeliveryFrom: 0, serviceFee: 0 };
const juice = { id: "juice", price: 300, discountPrice: 250, categoryId: "drinks" };
const live = (pct: number, extra: object) => ({
  discountPercent: pct,
  startsAt: new Date("2026-12-01"),
  endsAt: new Date("2027-01-01"),
  ...extra,
});

test("sale price wins only when lower", () => {
  assert.equal(basePrice(juice), 250);
  assert.equal(basePrice({ ...juice, discountPrice: 400 }), 300);
});

test("best live offer applies, expired and paused ones do not", () => {
  const offers = [
    live(10, { foodIds: ["burger"] }),
    live(20, { categoryId: "mains" }),
    live(50, { categoryId: "mains", isActive: false }),
    { ...live(60, { categoryId: "mains" }), endsAt: new Date("2026-12-20") },
  ];
  assert.equal(offerPercent(burger, offers, now), 20);
});

test("totals add delivery once and subtract offer discount", () => {
  const t = priceOrder(
    [
      { food: burger, unitPrice: 1000, qty: 2 },
      { food: juice, unitPrice: 250, qty: 1 },
    ],
    [live(10, { foodIds: ["burger"] })],
    fees,
    now,
  );
  assert.deepEqual(t, { subtotal: 2250, discount: 200, deliveryFee: 150, serviceFee: 0, total: 2200 });
});

test("size and extras add to the dish price, and unknown ones are refused", () => {
  assert.equal(unitPrice(pizza, "", []), 820);
  assert.equal(unitPrice(pizza, "Large", ["Cheese", "Bacon"]), 1270);
  assert.equal(unitPrice(pizza, "Huge", []), null);
  assert.equal(unitPrice(pizza, "Regular", ["Gold"]), null);
  assert.equal(unitPrice(burger, "Large", []), null);
});

test("an offer covers the size and extras too", () => {
  const t = priceOrder([{ food: pizza, unitPrice: 1270, qty: 2 }], [live(10, { categoryId: "pizza" })], fees, now);
  assert.equal(t.discount, 254);
});

test("delivery is free from the set food total, counted after the discount", () => {
  const free = { deliveryFee: 280, freeDeliveryFrom: 2000, serviceFee: 100 };
  const line = (qty: number) => [{ food: burger, unitPrice: 1000, qty }];
  assert.deepEqual(priceOrder(line(1), [], free, now), {
    subtotal: 1000,
    discount: 0,
    deliveryFee: 280,
    serviceFee: 100,
    total: 1380,
  });
  assert.equal(priceOrder(line(2), [], free, now).deliveryFee, 0);
  assert.equal(priceOrder(line(2), [live(10, { foodIds: ["burger"] })], free, now).deliveryFee, 280);
  assert.equal(priceOrder([], [], free, now).total, 0);
});

test("a code counts only when it is on the order, and covers the whole menu when it names no dishes", () => {
  const offers = [live(15, { code: "ZARA15" }), live(30, { code: "GRILL", categoryId: "mains" })];
  assert.equal(offerPercent(juice, offers, now), 0);
  assert.equal(offerPercent(juice, offers, now, "ZARA15"), 15);
  assert.equal(offerPercent(juice, offers, now, "GRILL"), 0);
  assert.equal(offerPercent(burger, offers, now, "GRILL"), 30);
  assert.equal(cleanCode(" zara 15 "), "ZARA15");
  assert.equal(cleanCode(undefined), "");
});

test("the same choices in another order are the same line", () => {
  assert.equal(lineKey("p", "Large", ["b", "a"]), lineKey("p", "Large", ["a", "b"]));
  assert.notEqual(lineKey("p", "Large", []), lineKey("p", "Regular", []));
});

test("malformed sizes on a dish are skipped", () => {
  assert.deepEqual(readOptions([{ name: "Large", adds: 200 }, { name: "" }, null, { name: "Odd", adds: "x" }]), [
    { name: "Large", adds: 200 },
    { name: "Odd", adds: 0 },
  ]);
  assert.deepEqual(readOptions("Large"), []);
});

test("quantity is clamped to a whole number from 1 to 99", () => {
  assert.equal(cleanQty(0), 1);
  assert.equal(cleanQty(2.7), 2);
  assert.equal(cleanQty(500), 99);
  assert.equal(cleanQty("3"), 1);
});
