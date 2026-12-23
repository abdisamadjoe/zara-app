/**
 * Server-side pricing. Mirrors lib/core/utils/pricing.dart in the app; this one is authoritative.
 * All amounts are integers in the smallest currency unit (cents).
 */

/** A size or an extra, and what it adds to the dish price. A dish's first size is the normal one and adds nothing. */
export interface FoodOption {
  name: string;
  adds: number;
}

export interface FoodPriceInfo {
  id: string;
  price: number;
  discountPrice?: number | null;
  categoryId: string;
  sizes?: FoodOption[];
  extras?: FoodOption[];
}

export interface OfferInfo {
  discountPercent: number;
  foodIds?: string[];
  categoryId?: string | null;
  /** When set, the offer counts only for orders that carry this code. */
  code?: string;
  isActive?: boolean;
  startsAt: Date;
  endsAt: Date;
}

export interface CartLine {
  food: FoodPriceInfo;
  /** One unit with its size and extras, before offers. */
  unitPrice: number;
  qty: number;
}

export interface Fees {
  deliveryFee: number;
  /** Food total from which delivery is free. 0 when it never is. */
  freeDeliveryFrom: number;
  serviceFee: number;
}

export function basePrice(f: FoodPriceInfo): number {
  return f.discountPrice != null && f.discountPrice < f.price ? f.discountPrice : f.price;
}

export function isLive(o: OfferInfo, now: Date): boolean {
  return o.isActive !== false && now >= o.startsAt && now < o.endsAt;
}

/** One unit with its size and extras, before offers. Null when the dish no longer comes that way. */
export function unitPrice(f: FoodPriceInfo, size: string, extras: string[]): number | null {
  let price = basePrice(f);
  if (size) {
    const found = (f.sizes ?? []).find((s) => s.name === size);
    if (!found) return null;
    price += found.adds;
  }
  for (const name of extras) {
    const found = (f.extras ?? []).find((e) => e.name === name);
    if (!found) return null;
    price += found.adds;
  }
  return price;
}

export function cleanCode(v: unknown): string {
  return typeof v === "string" ? v.replace(/\s/g, "").toUpperCase() : "";
}

/** Reads the sizes or extras saved on a dish, skipping anything malformed. */
export function readOptions(v: unknown): FoodOption[] {
  if (!Array.isArray(v)) return [];
  return v
    .filter((o) => o && typeof o.name === "string" && o.name)
    .map((o) => ({ name: o.name as string, adds: Math.round(Number(o.adds) || 0) }));
}

/** Two lines with the same key are the same dish made the same way. */
export function lineKey(foodId: string, size: string, extras: string[]): string {
  return [foodId, size, ...[...extras].sort()].join("|");
}

/** Highest live percentage that covers this dish. A code with no dishes and no category covers the whole menu. */
export function offerPercent(f: FoodPriceInfo, offers: OfferInfo[], now: Date, code = ""): number {
  let best = 0;
  for (const o of offers) {
    if (!isLive(o, now)) continue;
    if (o.code && o.code !== code) continue;
    const applies =
      (o.foodIds ?? []).includes(f.id) ||
      (!!o.categoryId && o.categoryId === f.categoryId) ||
      (!!o.code && !o.categoryId && (o.foodIds ?? []).length === 0);
    if (applies) best = Math.max(best, o.discountPercent);
  }
  return Math.min(best, 90);
}

export function priceOrder(lines: CartLine[], offers: OfferInfo[], fees: Fees, now: Date, code = "") {
  let subtotal = 0;
  let discount = 0;
  for (const l of lines) {
    subtotal += l.unitPrice * l.qty;
    discount += Math.round((l.unitPrice * offerPercent(l.food, offers, now, code)) / 100) * l.qty;
  }
  const food = subtotal - discount;
  const free = subtotal === 0 || (fees.freeDeliveryFrom > 0 && food >= fees.freeDeliveryFrom);
  const deliveryFee = free ? 0 : fees.deliveryFee;
  const serviceFee = subtotal === 0 ? 0 : fees.serviceFee;
  return { subtotal, discount, deliveryFee, serviceFee, total: food + deliveryFee + serviceFee };
}

/** Whole number between 1 and 99. */
export function cleanQty(q: unknown): number {
  const n = typeof q === "number" && Number.isFinite(q) ? Math.floor(q) : 1;
  return Math.min(99, Math.max(1, n));
}

export function formatMoney(cents: number, currency: string): string {
  try {
    return new Intl.NumberFormat("en-US", { style: "currency", currency }).format(cents / 100);
  } catch {
    return `${(cents / 100).toFixed(2)} ${currency}`;
  }
}
