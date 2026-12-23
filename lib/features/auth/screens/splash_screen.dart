import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/zara_logo.dart';
import '../providers/auth_providers.dart';

/// Looks the same as the native launch screen, so the app opens without a jump.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});
  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  /// Most launches are quicker than this and never show a spinner.
  late final Timer _slow;
  bool _showProgress = false;

  @override
  void initState() {
    super.initState();
    _slow = Timer(const Duration(seconds: 2), () => setState(() => _showProgress = true));
  }

  @override
  void dispose() {
    _slow.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final failed = ref.watch(sessionProvider) == SessionStage.error;
    final onDark = TextButton.styleFrom(foregroundColor: AppColors.onAccent);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.accent,
        body: Stack(
          children: [
            const Center(child: ZaraMark(size: 88, color: AppColors.onAccent)),
            SafeArea(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(Space.x32),
                  child: failed
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Your account did not load. Check your connection.',
                              textAlign: TextAlign.center,
                              style: AppText.body.copyWith(color: AppColors.onAccent),
                            ),
                            const SizedBox(height: Space.x8),
                            TextButton(
                              style: onDark,
                              onPressed: () => ref.invalidate(currentUserProvider),
                              child: const Text('Try again'),
                            ),
                            TextButton(style: onDark, onPressed: () => signOut(ref), child: const Text('Log out')),
                          ],
                        )
                      : _showProgress
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(color: AppColors.onAccent),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
