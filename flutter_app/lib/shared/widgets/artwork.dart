import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/music.dart';

/// Rounded artwork with a cached network image and a branded placeholder.
class ArtworkWidget extends StatelessWidget {
  const ArtworkWidget({
    super.key,
    this.artwork,
    this.url,
    this.size = 56,
    this.radius = 10,
    this.circle = false,
    this.icon = Icons.music_note_rounded,
    this.heroTag,
  });

  final Artwork? artwork;
  final String? url;
  final double size;
  final double radius;
  final bool circle;
  final IconData icon;
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final src = url ?? artwork?.bestFor(size);
    final placeholder = _Placeholder(icon: icon, size: size, seed: src);
    Widget image = src == null
        ? placeholder
        : CachedNetworkImage(
            imageUrl: src,
            width: size,
            height: size,
            fit: BoxFit.cover,
            memCacheWidth: (size * dpr).round(),
            fadeInDuration: const Duration(milliseconds: 180),
            placeholder: (_, _) => placeholder,
            errorWidget: (_, _, _) => placeholder,
          );
    image = ClipRRect(
      borderRadius: BorderRadius.circular(circle ? size / 2 : radius),
      child: ColoredBox(
        color: scheme.surfaceContainerHighest,
        child: SizedBox.square(dimension: size, child: image),
      ),
    );
    if (heroTag != null) image = Hero(tag: heroTag!, child: image);
    return image;
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.icon, required this.size, this.seed});

  final IconData icon;
  final double size;
  final String? seed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hue = ((seed?.hashCode ?? 0) % 360).toDouble().abs();
    final tint = HSLColor.fromAHSL(1, hue, 0.35, 0.28).toColor();
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(scheme.surfaceContainerHighest, tint, 0.5)!,
            scheme.surfaceContainerHigh,
          ],
        ),
      ),
      child: Center(
        child: Icon(
          icon,
          size: size * 0.38,
          color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
        ),
      ),
    );
  }
}

/// The Resonance mark: a pulse at the centre of expanding arcs.
class ResonanceLogo extends StatelessWidget {
  const ResonanceLogo({super.key, this.size = 64, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _LogoPainter(color ?? Theme.of(context).colorScheme.primary),
  );
}

class _LogoPainter extends CustomPainter {
  _LogoPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final unit = size.width / 2;
    canvas.drawCircle(center, unit * 0.18, Paint()..color = color);
    for (var i = 1; i <= 3; i++) {
      final radius = unit * (0.18 + i * 0.26);
      final paint = Paint()
        ..color = color.withValues(alpha: 1 - i * 0.24)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = unit * 0.11;
      final rect = Rect.fromCircle(center: center, radius: radius);
      canvas
        ..drawArc(rect, -math.pi * 0.32, math.pi * 0.64, false, paint)
        ..drawArc(rect, math.pi * 0.68, math.pi * 0.64, false, paint);
    }
  }

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) => oldDelegate.color != color;
}
