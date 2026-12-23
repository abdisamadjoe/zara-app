/** Deploy region. Keep it close to the Firestore database location. */
export const REGION = "europe-west1";

/** The restaurant's time zone; daily stats roll over at local midnight. */
export const TIME_ZONE = "Africa/Mogadishu";

/** The first order gets FIRST_ORDER_NUMBER + 1. */
export const FIRST_ORDER_NUMBER = 1000;

/** Must match AppConstants.ordersChannelId in the app. */
export const ANDROID_CHANNEL_ID = "zara_orders";

/** yyyyMMdd in the restaurant's time zone. */
export function dayKey(date: Date): string {
  const parts = new Intl.DateTimeFormat("en-CA", {
    timeZone: TIME_ZONE,
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).format(date);
  return parts.replace(/-/g, "");
}
