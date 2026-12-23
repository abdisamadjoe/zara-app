import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/net_image.dart';
import '../../../../models/offer.dart';

/// Running offers, one to a screen. Dots below when there are more to swipe to.
class OfferBanners extends StatefulWidget {
  const OfferBanners({super.key, required this.offers});
  final List<Offer> offers;

  @override
  State<OfferBanners> createState() => _OfferBannersState();
}

class _OfferBannersState extends State<OfferBanners> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final side = PageLayout.margin(context);
    final offers = widget.offers;
    return Padding(
      padding: const EdgeInsets.only(top: Space.x16),
      child: LayoutBuilder(
        builder: (_, box) => Column(
          children: [
            NotificationListener<ScrollUpdateNotification>(
              onNotification: (n) {
                final page = (n.metrics.pixels / box.maxWidth).round().clamp(0, offers.length - 1);
                if (page != _page) setState(() => _page = page);
                return false;
              },
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: offers.length > 1 ? const PageScrollPhysics() : const NeverScrollableScrollPhysics(),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final o in offers)
                        Container(
                          width: box.maxWidth,
                          padding: EdgeInsets.symmetric(horizontal: side),
                          child: _Banner(offer: o),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (offers.length > 1)
              Padding(
                padding: const EdgeInsets.only(top: Space.x12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < offers.length; i++)
                      AnimatedContainer(
                        duration: Motion.of(context),
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        width: i == _page ? Space.x16 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: i == _page ? AppColors.leaf : AppColors.sunken,
                          borderRadius: Corner.tag,
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.offer});
  final Offer offer;

  void _open(BuildContext context) {
    final cat = offer.categoryId;
    context.push(
      cat != null
          ? '/menu?category=$cat'
          : offer.foodIds.length == 1
          ? '/food/${offer.foodIds.first}'
          : '/menu?filter=offers',
    );
  }

  @override
  Widget build(BuildContext context) {
    final photo = offer.imageUrl.isNotEmpty;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Material(
          borderRadius: Corner.card,
          clipBehavior: Clip.antiAlias,
          color: AppColors.green200,
          child: Ink(
            decoration: const BoxDecoration(gradient: LinearGradient(colors: [AppColors.green200, AppColors.green100])),
            child: InkWell(
              onTap: () => _open(context),
              child: Stack(
                children: [
                  if (photo)
                    Positioned.fill(
                      child: FractionallySizedBox(
                        alignment: Alignment.centerRight,
                        widthFactor: 0.5,
                        child: CustomPaint(
                          painter: const _Sparks(),
                          child: NetImage(
                            offer.imageUrl,
                            icon: LucideIcons.tag,
                            alignment: Alignment.centerRight,
                            cutoutPadding: const EdgeInsets.fromLTRB(Space.x12, Space.x12, 0, Space.x8),
                          ),
                        ),
                      ),
                    ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 180),
                    child: FractionallySizedBox(
                      widthFactor: photo ? 0.56 : 1,
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(Space.x16, Space.x16, 0, Space.x16),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              offer.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.small.copyWith(fontWeight: FontWeight.w500, color: AppColors.text),
                            ),
                            Text('${offer.discountPercent}% OFF', style: AppText.display),
                            if (offer.subtitle.isNotEmpty)
                              Text(
                                offer.subtitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.caption.copyWith(color: AppColors.text),
                              ),
                            const SizedBox(height: Space.x12),
                            Container(
                              constraints: const BoxConstraints(minHeight: 40),
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: Space.x8),
                              decoration: const ShapeDecoration(color: Color(0xFF000000), shape: StadiumBorder()),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text('Order Now', style: AppText.name.copyWith(color: AppColors.onAccent)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Short white strokes flying off the food.
class _Sparks extends CustomPainter {
  const _Sparks();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.page
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    void stroke(double x1, double y1, double x2, double y2) =>
        canvas.drawLine(Offset(x1, size.height * y1), Offset(x2, size.height * y2), paint);
    stroke(2, 0.12, 14, 0.21);
    stroke(-4, 0.25, 6, 0.29);
    stroke(-10, 0.60, 0, 0.60);
    stroke(-8, 0.71, 4, 0.67);
  }

  @override
  bool shouldRepaint(_Sparks old) => false;
}
