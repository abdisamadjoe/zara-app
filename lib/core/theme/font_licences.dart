import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The Open Font License asks for its text to travel with the fonts. Shown under About, Open source licences.
void registerFontLicences() {
  LicenseRegistry.addLicense(() async* {
    for (final font in ['Manrope', 'Inter']) {
      yield LicenseEntryWithLineBreaks([font], await rootBundle.loadString('assets/fonts/OFL-$font.txt'));
    }
  });
}
