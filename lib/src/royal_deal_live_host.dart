import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

/// Localized motion of the approved photographic host. The surrounding
/// artwork and all of the interactive suitcase hit targets remain stationary.
class RoyalDealHostMotion {
  const RoyalDealHostMotion._();

  static const artSize = Size(941, 1672);
  // Ends just above the first row of cases; excludes logo/title and balances.
  static const region = Rect.fromLTRB(297, 244, 653, 690);

  /// Returns a displacement in original artwork pixels. All four edges are
  /// anchored so the patch meets the unchanged stage without a moving seam.
  static Offset displacement(double x, double y, double phase) {
    if (x <= 0 || x >= 1 || y <= 0 || y >= 1) return Offset.zero;
    final t = phase * 2 * math.pi;
    final edge = math.pow(math.sin(math.pi * x) * math.sin(math.pi * y), .75).toDouble();
    double influence(double cx, double cy, double rx, double ry) {
      final dx = (x - cx) / rx;
      final dy = (y - cy) / ry;
      return math.exp(-(dx * dx + dy * dy));
    }
    final head = influence(.49, .19, .23, .24);
    final chest = influence(.55, .65, .38, .36);
    final hand = influence(.33, .53, .20, .20);
    final sway = math.sin(t);
    final breath = math.sin(2 * t);
    final gesture = math.sin(t) * .70 + math.sin(2 * t) * .30;
    return Offset(
      edge * (6 * sway * chest + 5 * sway * head + 14 * gesture * hand),
      edge * (-5 * breath * chest + 5 * math.sin(t) * head - 11 * gesture * hand),
    );
  }
}

/// Animates the image texture rather than scaling the full game board.
/// The image cache shares the source with the board below this overlay.
class RoyalDealLiveHost extends StatefulWidget {
  const RoyalDealLiveHost({super.key, required this.asset, this.active = true});
  final String asset;
  final bool active;

  @override
  State<RoyalDealLiveHost> createState() => _RoyalDealLiveHostState();
}

class _RoyalDealLiveHostState extends State<RoyalDealLiveHost>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 7600),
  );
  ImageStream? _stream;
  ImageInfo? _image;
  late final ImageStreamListener _listener = ImageStreamListener(
    _onImage, onError: (Object error, StackTrace? stack) {
      // The untouched board is always visible if texture loading fails.
    },
  );

  bool get _enabled => widget.active &&
    !(MediaQuery.maybeOf(context)?.disableAnimations ?? false) &&
    TickerMode.of(context);

  void _onImage(ImageInfo info, bool synchronousCall) {
    if (!mounted) {
      info.dispose();
      return;
    }
    final previous = _image;
    setState(() => _image = info);
    // Keep the previous image alive until this frame's painter is replaced.
    if (previous != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
    }
  }

  void _sync() {
    if (!_enabled) {
      _clock.stop();
      return;
    }
    final stream = AssetImage(widget.asset).resolve(
      createLocalImageConfiguration(context),
    );
    if (_stream?.key != stream.key) {
      _stream?.removeListener(_listener);
      _stream = stream;
      stream.addListener(_listener);
    }
    if (!_clock.isAnimating) _clock.repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(covariant RoyalDealLiveHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.asset != widget.asset || oldWidget.active != widget.active) {
      _sync();
    }
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    _image?.dispose();
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final image = _image?.image;
    if (!_enabled || image == null) return const SizedBox.expand();
    return IgnorePointer(
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: CustomPaint(
            key: const ValueKey('royal-deal-live-host'),
            painter: _HostPainter(image, _clock),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

class _HostPainter extends CustomPainter {
  _HostPainter(this.image, this.clock) : super(repaint: clock);
  final ui.Image image;
  final Animation<double> clock;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    const rect = RoyalDealHostMotion.region;
    const art = RoyalDealHostMotion.artSize;
    const columns = 22;
    const rows = 28;
    final points = <Offset>[];
    final texture = <Offset>[];
    final indices = <int>[];
    for (var j = 0; j <= rows; j++) {
      final y = j / rows;
      for (var i = 0; i <= columns; i++) {
        final x = i / columns;
        final delta = RoyalDealHostMotion.displacement(x, y, clock.value);
        points.add(Offset(
          (x + delta.dx / rect.width) * size.width,
          (y + delta.dy / rect.height) * size.height,
        ));
        texture.add(Offset(
          (rect.left + x * rect.width) / art.width * image.width,
          (rect.top + y * rect.height) / art.height * image.height,
        ));
        if (j < rows && i < columns) {
          final a = j * (columns + 1) + i;
          final b = a + columns + 1;
          indices.addAll([a, a + 1, b, a + 1, b + 1, b]);
        }
      }
    }
    final identity = Float64List.fromList([
      1, 0, 0, 0, 0, 1, 0, 0,
      0, 0, 1, 0, 0, 0, 0, 1,
    ]);
    final shader = ui.ImageShader(image, TileMode.clamp, TileMode.clamp, identity,
      filterQuality: FilterQuality.medium);
    final mesh = ui.Vertices(ui.VertexMode.triangles, points,
      textureCoordinates: texture, indices: indices);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.drawVertices(mesh, BlendMode.srcOver,
      Paint()..shader = shader..filterQuality = FilterQuality.medium);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _HostPainter oldDelegate) =>
    oldDelegate.image != image || oldDelegate.clock != clock;
}
