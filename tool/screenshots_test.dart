import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zara/core/widgets/net_image.dart';
import 'package:zara/demo/demo_data.dart';
import 'package:zara/demo/demo_screens.dart';

import '../test/support/screen_harness.dart';

/// Draws every screen to a PNG without a phone:
///   flutter test tool/screenshots_test.dart --dart-define=OUT=/tmp/shots [--dart-define=SCALE=2] [--dart-define=TABLET=true] [--dart-define=SMALL=true]
const _out = String.fromEnvironment('OUT', defaultValue: 'build/screenshots');
const _only = String.fromEnvironment('ONLY');

void main() {
  setUpAll(() async {
    await loadFonts();
    HttpOverrides.global = null;
    final client = HttpClient();
    final urls = {
      for (final f in DemoData.foods) f.imageUrl,
      for (final c in DemoData.categories) c.imageUrl,
      for (final o in DemoData.offers) o.imageUrl,
    }..remove('');
    await Future.wait(
      urls.map((u) async {
        try {
          final response = await (await client.getUrl(Uri.parse(u))).close();
          if (response.statusCode != 200) return;
          final codec = await ui.instantiateImageCodec(await consolidateHttpClientResponseBytes(response));
          photos[u] = await FoodPhoto.read((await codec.getNextFrame()).image);
        } catch (_) {
          // The photo stays a grey block.
        }
      }),
    );
    client.close();
  });

  for (final screen in demoScreens.where((s) => _only.isEmpty || _only.split(',').any(s.name.contains))) {
    testWidgets(screen.name, (tester) async {
      // Tests draw shadows as solid blocks unless told otherwise.
      debugDisableShadows = false;
      await openScreen(
        tester,
        screen,
        size: const bool.fromEnvironment('TABLET')
            ? tablet
            : (const bool.fromEnvironment('SMALL') ? phone : const Size(411, 914)),
        textScale: double.parse(const String.fromEnvironment('SCALE', defaultValue: '1')),
      );
      await saveShot(tester, '$_out/${screen.name}.png');
      if (const bool.fromEnvironment('END')) {
        await scrollThrough(tester);
        await saveShot(tester, '$_out/${screen.name}_end.png');
      }
      debugDisableShadows = true;
    });
  }
}
