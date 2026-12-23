import 'package:flutter_test/flutter_test.dart';
import 'package:zara/demo/demo_screens.dart';

import '../support/screen_harness.dart';

/// Touch targets of at least 48 and a name on everything tappable. Contrast is worked out from the colours
/// themselves in test/tokens_test.dart: sampling pixels misreads thin text.
void main() {
  setUpAll(loadFonts);
  for (final screen in demoScreens) {
    testWidgets(screen.name, (tester) async {
      final semantics = tester.ensureSemantics();
      await openScreen(tester, screen);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantics.dispose();
    });
  }
}
