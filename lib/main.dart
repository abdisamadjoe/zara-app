import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/router/app_router.dart';
import 'core/theme/font_licences.dart';
import 'demo/demo_overrides.dart';
import 'demo/demo_screens.dart';

/// The app on its local database: sample data to start with, and every change is kept on the phone.
/// Log in with one of the accounts in lib/demo/demo_auth.dart. lib/main_firebase.dart runs on a real backend.
///
///   flutter run                                # from the welcome page, or whoever logged in last
///   flutter run --dart-define=ROLE=customer    # straight in as the customer
///   flutter run --dart-define=ROLE=admin       # straight in as the admin
///   flutter run --dart-define=TOUR=true        # walks every screen (for screenshots)
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicences();
  final prefs = await SharedPreferences.getInstance();
  await seedDemoPrefs(prefs);

  final container = ProviderContainer(overrides: demoOverrides(prefs));
  runApp(UncontrolledProviderScope(container: container, child: const ZaraApp()));

  if (const bool.fromEnvironment('TOUR')) unawaited(_tour(container));
}

/// Visits each screen and prints `ZARA_TOUR:name` once it has settled, so a script can screenshot it.
Future<void> _tour(ProviderContainer container) async {
  await Future<void>.delayed(const Duration(seconds: 4));
  final router = container.read(routerProvider);
  for (final screen in demoScreens.where((s) => s.tap == null)) {
    container.read(demoStageProvider.notifier).set(screen.stage);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    router.go(screen.go);
    if (screen.push != null) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      unawaited(router.push(screen.push!, extra: screen.extra));
    }
    await Future<void>.delayed(const Duration(milliseconds: 2500));
    // ignore: avoid_print
    print('ZARA_TOUR:${screen.name}');
    await Future<void>.delayed(const Duration(milliseconds: 1500));
  }
  // ignore: avoid_print
  print('ZARA_TOUR:done');
}
