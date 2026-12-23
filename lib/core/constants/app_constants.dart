abstract final class AppConstants {
  static const appName = 'Zara';

  /// Keep in step with `version` in pubspec.yaml (a test checks this).
  static const version = '1.0.0';
  static const maxImageBytes = 5 * 1024 * 1024;
  static const paymentCash = 'cash';

  /// Must match REGION in functions/src/config.ts.
  static const functionsRegion = 'europe-west1';
  static const ordersChannelId = 'zara_orders';
  static const ordersChannelName = 'Order updates';
}
