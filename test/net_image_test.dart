import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zara/core/widgets/net_image.dart';

/// 200 by 100: a red block at (50, 20, 100, 40), on nothing or on white.
Future<ui.Image> _picture({required bool background}) {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  if (background) canvas.drawColor(const Color(0xFFFFFFFF), BlendMode.src);
  canvas.drawRect(const Rect.fromLTWH(50, 20, 100, 40), Paint()..color = const Color(0xFFFF0000));
  return recorder.endRecording().toImage(200, 100);
}

Future<Uint8List> _png({required bool background}) async =>
    (await (await _picture(background: background)).toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();

void main() {
  testWidgets('food cut out of its background is found, an ordinary photo is left alone', (tester) async {
    await tester.runAsync(() async {
      final cut = (await FoodPhoto.read(await _picture(background: false))).cutout!;
      // Measured on a small copy, so within a few pixels.
      expect(cut.left, closeTo(50, 4));
      expect(cut.top, closeTo(20, 3));
      expect(cut.right, closeTo(150, 4));
      expect(cut.bottom, closeTo(60, 3));
      expect((await FoodPhoto.read(await _picture(background: true))).cutout, isNull);
    });
  });

  testWidgets('a photo loads, and shows again straight from memory', (tester) async {
    final files = await tester.runAsync(
      () async => {'cut': await _png(background: false), 'photo': await _png(background: true)},
    );
    NetImage.debugPhotos = null;
    final original = NetImage.provider;
    NetImage.provider = (url) => MemoryImage(files![url]!);
    addTearDown(() => NetImage.provider = original);

    Finder clips() => find.descendant(of: find.byType(NetImage), matching: find.byType(ClipRRect));
    Finder paints() => find.descendant(of: find.byType(NetImage), matching: find.byType(CustomPaint));
    Widget page(String url, {Key? key}) => Directionality(
      key: key,
      textDirection: TextDirection.ltr,
      child: Center(child: SizedBox(width: 100, height: 100, child: NetImage(url))),
    );
    Future<void> load() async {
      for (var i = 0; i < 20 && paints().evaluate().isEmpty; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump();
      }
    }

    await tester.pumpWidget(page('cut'));
    expect(find.byType(PhotoWaiting), findsOneWidget, reason: 'never a blank space while it loads');
    await load();
    expect(find.byType(PhotoWaiting), findsNothing);
    expect(paints(), findsOneWidget);
    expect(clips(), findsNothing, reason: 'nothing behind a cut-out');

    await tester.pumpWidget(page('photo'));
    await load();
    expect(clips(), findsOneWidget, reason: 'an ordinary photo keeps its frame');

    // A new widget with the same photo: drawn in its first frame, without errors.
    await tester.pumpWidget(page('photo', key: UniqueKey()));
    expect(tester.takeException(), isNull);
    expect(paints(), findsOneWidget);
    await tester.pumpWidget(page('cut', key: UniqueKey()));
    expect(tester.takeException(), isNull);
    expect(paints(), findsOneWidget);
  });
}
