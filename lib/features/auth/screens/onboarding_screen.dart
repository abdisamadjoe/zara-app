import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/green_page.dart';
import '../../../core/widgets/zara_logo.dart';
import '../../../services/service_providers.dart';

const onboardingSeenKey = 'onboarding_seen';

/// One page, shown once: a boda riding over a pizza, what Zara does in one sentence, and the way in.
class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  Future<void> _start(BuildContext context, WidgetRef ref) async {
    await ref.read(sharedPrefsProvider).setBool(onboardingSeenKey, true);
    if (context.mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final side = PageLayout.margin(context);
    final MediaQueryData(:padding, :size, :textScaler) = MediaQuery.of(context);
    final roomy = textScaler.scale(10) <= 13 && size.height >= 600;

    final words = Padding(
      padding: EdgeInsets.fromLTRB(side, padding.top + Space.x16, side, 0),
      child: Column(
        children: [
          const ZaraLogo(size: 24),
          const SizedBox(height: Space.x24),
          Semantics(
            header: true,
            child: const Text.rich(
              TextSpan(
                text: 'From Our Oven\n',
                children: [
                  TextSpan(
                    text: 'to Your Door',
                    style: TextStyle(color: AppColors.accent),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
              style: AppText.welcome,
            ),
          ),
        ],
      ),
    );
    final sheet = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SheetTop(),
        ColoredBox(
          color: AppColors.page,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: side),
                child: Text(
                  'Order, follow your rider, pay in cash.',
                  textAlign: TextAlign.center,
                  style: AppText.body.copyWith(color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: Space.x4),
              BottomBar(
                line: false,
                child: PrimaryButton(label: 'Get Started', onPressed: () => _start(context, ref)),
              ),
            ],
          ),
        ),
      ],
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.green200, AppColors.green300],
            ),
          ),
          child: Column(
            children: [
              Expanded(
                child: roomy
                    ? Column(
                        children: [
                          words,
                          const Expanded(child: _BodaOnPizza()),
                        ],
                      )
                    // Large text or a very low screen: the picture keeps its size and the page scrolls.
                    : ListView(
                        padding: EdgeInsets.zero,
                        physics: const ClampingScrollPhysics(),
                        children: [
                          words,
                          const SizedBox(height: 300, child: _BodaOnPizza()),
                        ],
                      ),
              ),
              // Sits over the lower edge of the pizza.
              sheet,
            ],
          ),
        ),
      ),
    );
  }
}

/// The two photos as one picture. It fills the space it gets: the pizza runs off both sides of a phone and
/// under the white sheet, and the boda rolls in once its photo is ready.
class _BodaOnPizza extends StatelessWidget {
  const _BodaOnPizza();

  static const _pizza = AssetImage('assets/images/pizza.webp');
  static const _boda = AssetImage('assets/images/rider.webp');

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: 'A Zara delivery rider on a motorcycle, riding over a large pizza',
    child: LayoutBuilder(
      builder: (_, box) {
        // Heights as a part of the boda's width.
        const bodaHigh = 880 / 1200, pizzaWide = 1.36, pizzaHigh = pizzaWide * 984 / 1440;
        // How far down the pizza the tyres touch, and the empty strip under them in the photo.
        const touch = 0.42, wheels = 0.07;
        // Part of the pizza lies under the sheet: a little when there is room, more on a low screen.
        const most = 0.24, least = 0.08;
        double high(double hidden) => bodaHigh - wheels + pizzaHigh * (1 - touch - hidden) + 0.05;
        final boda = (box.maxHeight / high(most)).clamp(0.0, box.maxWidth);
        final spare = box.maxHeight / boda - high(most);
        final hidden = (most - spare / pizzaHigh).clamp(least, most);
        final pizzaTop = box.maxHeight - boda * pizzaHigh * (1 - hidden);
        return Stack(
          // The pizza goes on behind the round corners of the sheet, which is drawn after it.
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: (box.maxWidth - boda * pizzaWide) / 2,
              top: pizzaTop,
              width: boda * pizzaWide,
              child: const Image(image: _pizza, excludeFromSemantics: true),
            ),
            Positioned(
              left: (box.maxWidth - boda) / 2,
              top: pizzaTop + boda * (pizzaHigh * touch - bodaHigh + wheels),
              width: boda,
              child: Image(
                image: _boda,
                excludeFromSemantics: true,
                frameBuilder: (context, child, frame, atOnce) => AnimatedSlide(
                  offset: frame == null ? const Offset(-0.4, 0) : Offset.zero,
                  duration: Motion.of(context),
                  curve: Motion.curve,
                  child: AnimatedOpacity(opacity: frame == null ? 0 : 1, duration: Motion.of(context), child: child),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}
