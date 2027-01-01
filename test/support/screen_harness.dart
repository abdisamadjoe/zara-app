import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zara/app.dart';
import 'package:zara/core/router/app_router.dart';
import 'package:zara/core/widgets/net_image.dart';
import 'package:zara/demo/demo_overrides.dart';
import 'package:zara/demo/demo_screens.dart';
import 'package:zara/features/auth/screens/onboarding_screen.dart';

const phone = Size(360, 720);
const tablet = Size(900, 1200);

/// Real fonts, so text takes the space it takes on a phone.
Future<void> loadFonts() async {
  Future<void> load(String family, List<String> assets) async {
    final loader = FontLoader(family);
    for (final a in assets) {
      loader.addFont(rootBundle.load(a));
    }
    await loader.load();
  }

  await load('ZaraSans', [
    for (final w in ['Regular', 'Medium', 'SemiBold']) 'assets/fonts/ZaraSans-$w.ttf',
  ]);
  await load('ZaraIcons', ['assets/fonts/ZaraIcons.ttf']);
  await load('packages/lucide_icons_flutter/Lucide', ['packages/lucide_icons_flutter/assets/lucide.ttf']);
}

/// Photos decoded ahead of time (screenshots only). Without them, photos draw as a grey block.
final photos = <String, FoodPhoto>{};

final _shot = GlobalKey();

/// Opens [screen] with the demo data and lets it settle.
Future<void> openScreen(
  WidgetTester tester,
  DemoScreen screen, {
  Size size = phone,
  double textScale = 1,
  List<Override> Function() content = demoContent,
}) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = size * 2;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  NetImage.debugPhotos = photos;

  SharedPreferences.setMockInitialValues({onboardingSeenKey: true});
  final prefs = await SharedPreferences.getInstance();
  await seedDemoPrefs(prefs);
  final container = ProviderContainer(overrides: [...demoSession(prefs), ...content()]);
  addTearDown(container.dispose);
  container.read(demoStageProvider.notifier).set(screen.stage);

  await tester.pumpWidget(
    RepaintBoundary(
      key: _shot,
      child: UncontrolledProviderScope(container: container, child: const ZaraApp()),
    ),
  );
  await _settle(tester);
  final router = container.read(routerProvider);
  router.go(screen.go);
  await _settle(tester);
  if (screen.push != null) {
    router.push(screen.push!, extra: screen.extra);
    await _settle(tester);
  }
  if (screen.tap != null) {
    final text = find.text(screen.tap!);
    final target = text.evaluate().isEmpty ? find.byTooltip(screen.tap!) : text;
    await tester.ensureVisible(target.last);
    await tester.pump();
    await tester.tap(target.last);
    await _settle(tester);
  }
  // Nothing may outlive the test: timers stop when the tree goes.
  addTearDown(() => tester.pumpWidget(const SizedBox()));
}

/// Not pumpAndSettle: a blinking cursor or a countdown never settles.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Scrolls the page to the end so everything on it gets laid out.
Future<void> scrollThrough(WidgetTester tester) async {
  final vertical = find.byWidgetPredicate(
    (w) => w is Scrollable && axisDirectionToAxis(w.axisDirection) == Axis.vertical,
  );
  if (vertical.hitTestable().evaluate().isEmpty) return;
  for (var i = 0; i < 12; i++) {
    final position = tester.state<ScrollableState>(vertical.hitTestable().first).position;
    if (position.pixels >= position.maxScrollExtent) return;
    position.jumpTo((position.pixels + 500).clamp(0, position.maxScrollExtent));
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> saveShot(WidgetTester tester, String path) async {
  // Pictures that come with the app are read from disk, which a test does not wait for by itself.
  await tester.runAsync(() async {
    for (final e in find.byType(Image, skipOffstage: false).evaluate()) {
      await precacheImage((e.widget as Image).image, e);
    }
  });
  await _settle(tester);
  await tester.runAsync(() async {
    final boundary = _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path)
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

/// Opens every screen and scrolls it to the end. Any overflow or layout error fails the test.
void walkScreens({Size size = phone, double textScale = 1, List<Override> Function() content = demoContent}) {
  setUpAll(loadFonts);
  for (final screen in demoScreens) {
    testWidgets(screen.name, (tester) async {
      await openScreen(tester, screen, size: size, textScale: textScale, content: content);
      expect(tester.takeException(), isNull);
      await scrollThrough(tester);
      expect(tester.takeException(), isNull);
    });
  }
}
