import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';

/// A loaded photo, and where the food sits in it when the background has been cut away.
class FoodPhoto {
  const FoodPhoto(this.image, this.cutout);
  final ui.Image image;

  /// The part of [image] that is not see-through. Null for an ordinary photo with a background.
  final Rect? cutout;

  static const _grid = 96;

  /// Looks at a small copy: corners that are see-through mean the food was cut out.
  static Future<FoodPhoto> read(ui.Image image) async {
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Rect.fromLTWH(0, 0, _grid.toDouble(), _grid.toDouble()),
      Paint()..filterQuality = FilterQuality.medium,
    );
    final small = await recorder.endRecording().toImage(_grid, _grid);
    final ByteData? data = await small.toByteData();
    small.dispose();
    if (data == null) return FoodPhoto(image, null);

    bool solid(int x, int y) => data.getUint8((y * _grid + x) * 4 + 3) > 24;
    const end = _grid - 1;
    final clear = [solid(0, 0), solid(end, 0), solid(0, end), solid(end, end)].where((s) => !s).length;
    if (clear < 2) return FoodPhoto(image, null);

    var left = _grid, top = _grid, right = 0, bottom = 0;
    for (var y = 0; y < _grid; y++) {
      for (var x = 0; x < _grid; x++) {
        if (!solid(x, y)) continue;
        left = math.min(left, x);
        right = math.max(right, x + 1);
        top = math.min(top, y);
        bottom = math.max(bottom, y + 1);
      }
    }
    if (right <= left || bottom <= top) return FoodPhoto(image, null);
    final sx = image.width / _grid, sy = image.height / _grid;
    return FoodPhoto(image, Rect.fromLTRB(left * sx, top * sy, right * sx, bottom * sy));
  }
}

/// A dish, category or offer photo. Food that was cut out of its background is shown whole, with nothing behind it.
/// Any other photo fills the space, with [radius] corners.
/// The name is always next to it, so it is hidden from screen readers.
class NetImage extends StatefulWidget {
  const NetImage(
    this.url, {
    super.key,
    this.radius = BorderRadius.zero,
    this.icon = LucideIcons.utensils,
    this.alignment = Alignment.center,
    this.cutoutPadding = EdgeInsets.zero,
  });

  final String url;
  final BorderRadius radius;
  final IconData icon;

  /// Where a cut-out sits in the space it does not fill.
  final Alignment alignment;

  /// Air around a cut-out. An ordinary photo still goes to the edges.
  final EdgeInsets cutoutPadding;

  /// Where photos come from. Tests swap it for one that needs no network.
  @visibleForTesting
  static ImageProvider Function(String url) provider = _provider;

  /// Demo mode keeps the photos the admin picks on the phone.
  static ImageProvider _provider(String url) =>
      url.startsWith('file:') ? FileImage(File.fromUri(Uri.parse(url))) : CachedNetworkImageProvider(url);

  /// Lets tests show photos without a network: a missing one draws as a grey block.
  @visibleForTesting
  static Map<String, FoodPhoto>? debugPhotos;

  @override
  State<NetImage> createState() => _NetImageState();
}

class _NetImageState extends State<NetImage> {
  /// What was found in each photo, so one that has been seen before does not flicker.
  static final _cutouts = <String, Rect?>{};

  ImageStream? _stream;
  late final _listener = ImageStreamListener(_loaded, onError: (_, _) => _fail());
  ImageInfo? _info;
  FoodPhoto? _photo;
  bool _failed = false;
  int _width = 0;

  @override
  void didUpdateWidget(covariant NetImage old) {
    super.didUpdateWidget(old);
    if (old.url != widget.url) {
      _drop();
      _width = 0;
    }
  }

  @override
  void dispose() {
    _drop();
    super.dispose();
  }

  void _drop() {
    _stream?.removeListener(_listener);
    _stream = null;
    _info?.dispose();
    _info = null;
    _photo = null;
    _failed = false;
  }

  /// Decodes at about the size it is drawn: cut-outs have empty edges, so a little more than that.
  void _load(double width) {
    final wanted = ((width * MediaQuery.devicePixelRatioOf(context) * 1.4) / 240).ceil().clamp(1, 6) * 240;
    if (wanted <= _width) return;
    _width = wanted;
    _stream?.removeListener(_listener);
    _stream = ResizeImage(
      NetImage.provider(widget.url),
      width: wanted,
      policy: ResizeImagePolicy.fit,
    ).resolve(createLocalImageConfiguration(context))..addListener(_listener);
  }

  void _loaded(ImageInfo info, bool sync) {
    final url = widget.url;
    final key = '$url@${info.image.width}';
    if (_cutouts.containsKey(key)) {
      // Already in memory: this can arrive in the middle of a build, which then goes on to draw it.
      if (sync) return _show(info, FoodPhoto(info.image, _cutouts[key]));
      if (!mounted) return info.dispose();
      return setState(() => _show(info, FoodPhoto(info.image, _cutouts[key])));
    }
    FoodPhoto.read(info.image).then((photo) {
      _cutouts[key] = photo.cutout;
      if (!mounted || url != widget.url) return info.dispose();
      setState(() => _show(info, photo));
    });
  }

  void _show(ImageInfo info, FoodPhoto photo) {
    _info?.dispose();
    _info = info;
    _photo = photo;
  }

  void _fail() {
    if (mounted && _photo == null) setState(() => _failed = true);
  }

  @override
  Widget build(BuildContext context) {
    final debug = NetImage.debugPhotos;
    if (widget.url.isEmpty) return _framed(_fallback);
    if (debug != null) return _draw(debug[widget.url], const ColoredBox(color: Color(0xFFD9D9D6)));
    return LayoutBuilder(
      builder: (_, box) {
        if (box.biggest.isFinite) _load(box.maxWidth);
        return _draw(_photo, _failed ? _fallback : const PhotoWaiting());
      },
    );
  }

  Widget get _fallback => ColoredBox(
    color: AppColors.raised,
    child: Center(child: Icon(widget.icon, size: 22, color: AppColors.textMuted)),
  );

  Widget _framed(Widget child) => ExcludeSemantics(
    child: ClipRRect(
      borderRadius: widget.radius,
      child: SizedBox.expand(child: child),
    ),
  );

  Widget _draw(FoodPhoto? photo, Widget waiting) {
    if (photo == null) return _framed(waiting);
    final painted = CustomPaint(painter: _PhotoPainter(photo, widget.alignment), size: Size.infinite);
    return photo.cutout == null
        ? _framed(painted)
        : ExcludeSemantics(
            child: Padding(padding: widget.cutoutPadding, child: painted),
          );
  }
}

/// Holds the place of a photo that is still on its way: a faint plate that works on white and on green.
class PhotoWaiting extends StatelessWidget {
  const PhotoWaiting({super.key});

  @override
  Widget build(BuildContext context) => const Center(
    child: FractionallySizedBox(
      widthFactor: 0.7,
      heightFactor: 0.7,
      child: DecoratedBox(
        decoration: BoxDecoration(color: AppColors.photoWaiting, shape: BoxShape.circle),
      ),
    ),
  );
}

class _PhotoPainter extends CustomPainter {
  const _PhotoPainter(this.photo, this.alignment);
  final FoodPhoto photo;
  final Alignment alignment;

  @override
  void paint(Canvas canvas, Size size) {
    final image = photo.image;
    final whole = Size(image.width.toDouble(), image.height.toDouble());
    final paint = Paint()
      ..filterQuality = FilterQuality.medium
      ..isAntiAlias = true;
    final cutout = photo.cutout;
    if (cutout == null) {
      final fit = applyBoxFit(BoxFit.cover, whole, size);
      canvas.drawImageRect(
        image,
        Alignment.center.inscribe(fit.source, Offset.zero & whole),
        Offset.zero & size,
        paint,
      );
    } else {
      final fit = applyBoxFit(BoxFit.contain, cutout.size, size);
      canvas.drawImageRect(image, cutout, alignment.inscribe(fit.destination, Offset.zero & size), paint);
    }
  }

  @override
  bool shouldRepaint(_PhotoPainter old) => old.photo != photo || old.alignment != alignment;
}
