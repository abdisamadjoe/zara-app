import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../models/app_user.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_tokens.dart';

/// A portrait a customer can use as their picture. The people are computer-made and do not exist;
/// where the pictures come from is in the README.
class Portrait {
  const Portrait(this.id, this.label);

  /// What is stored on the account. Never reuse an id for another face.
  final String id;

  /// Read out by a screen reader.
  final String label;

  String get asset => 'assets/images/avatars/$id.webp';

  static Portrait? byId(String id) => all.where((p) => p.id == id).firstOrNull;

  static const all = [
    Portrait('01', 'Woman in a blue headscarf'),
    Portrait('02', 'Man in a mustard shirt'),
    Portrait('03', 'Smiling woman in a cream headscarf'),
    Portrait('04', 'Man in a light blue shirt'),
    Portrait('05', 'Woman in a pale blue headscarf'),
    Portrait('06', 'Man with short curls'),
    Portrait('07', 'Woman in an orange head wrap'),
    Portrait('08', 'Man in a navy shirt'),
    Portrait('09', 'Woman in a black headscarf'),
    Portrait('10', 'Man in a white T-shirt'),
    Portrait('11', 'Woman with hoop earrings'),
    Portrait('12', 'Smiling man in a dark shirt'),
    Portrait('13', 'Older woman in a white headscarf'),
    Portrait('14', 'Man with a short beard, outdoors'),
    Portrait('15', 'Smiling woman in green'),
    Portrait('16', 'Man in a striped shirt'),
    Portrait('17', 'Young woman in a black headscarf, looking aside'),
    Portrait('18', 'Smiling man in a patterned shirt'),
    Portrait('19', 'Woman in a light blue top'),
    Portrait('20', 'Young man in a grey shirt'),
    Portrait('21', 'Woman in a red headscarf'),
    Portrait('22', 'Smiling man in a shirt and tie'),
    Portrait('23', 'Young woman in a white T-shirt'),
    Portrait('24', 'Young man in a dark red T-shirt'),
    Portrait('25', 'Grandmother in a bright blue headscarf'),
    Portrait('26', 'Man in a yellow T-shirt'),
    Portrait('27', 'Older woman in a green head wrap'),
    Portrait('28', 'Man in a grey T-shirt'),
    Portrait('29', 'Grandmother in a grey headscarf'),
    Portrait('30', 'Grandfather with white hair'),
  ];
}

/// A person in a circle: the portrait they chose, or the first letters of their name.
class UserPhoto extends StatelessWidget {
  const UserPhoto({
    super.key,
    required this.name,
    this.avatar = '',
    this.size = Space.x48,
    this.color = AppColors.chosen,
  });

  final String name;

  /// The id of a [Portrait]. Empty, or one this version does not know, shows the letters.
  final String avatar;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final portrait = Portrait.byId(avatar);
    final letters = AppUser.initialsOf(name);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: portrait != null
            ? Image.asset(portrait.asset, width: size, height: size, fit: BoxFit.cover, gaplessPlayback: true)
            : letters.isEmpty
            ? Icon(LucideIcons.userRound, size: size * 0.5, color: AppColors.text)
            : Text(
                letters,
                textScaler: TextScaler.noScaling,
                style: AppText.title.copyWith(fontSize: size * 0.36, height: 1.2, letterSpacing: 0),
              ),
      ),
    );
  }
}
