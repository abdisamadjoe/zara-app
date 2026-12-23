import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

import '../widgets/feedback.dart';

/// Opens the phone app with [number] filled in.
Future<void> callPhone(BuildContext context, String number) async {
  var opened = false;
  try {
    opened = await launchUrl(Uri(scheme: 'tel', path: number));
  } catch (_) {}
  if (!opened && context.mounted) showSnack(context, 'The phone app did not open. Call $number', error: true);
}
