import 'dart:math' show Random;
import 'dart:ui' show Canvas, Size, Offset, Paint, Path, Rect, Color, PaintingStyle;

import 'package:flutter/material.dart' show Colors, LinearGradient, Alignment;

import '../../utils/constants.dart';

class MountainLayer {
  final List<Offset> vertices;
  final Color color;
  final double speedFactor;

  MountainLayer({
    required this.vertices,
    required this.color,
    required this.speedFactor,
  });
}

class ParallaxBackground {
  final List<MountainLayer> _layers = [];
  final Random _random = Random(42);

  ParallaxBackground() {
    _generateMountains();
  }

  void _generateMountains() {
    for (int layer = 0; layer < 2; layer++) {
      final vertices = <Offset>[];
      final count = 12;
      final spacing = 15.0;
      final maxHeight = 80.0 - layer * 20.0;
      final baseY = 120.0 + layer * 20.0;

      for (int i = 0; i < count; i++) {
        final x = i * spacing;
        final height = _random.nextDouble() * maxHeight + 20.0;
        vertices.add(Offset(x, baseY));
        vertices.add(Offset(x + spacing * 0.5, baseY - height));
      }
      vertices.add(Offset(count * spacing, baseY));

      final color = layer == 0
          ? GameConstants.mountainColor
          : GameConstants.mountainColor.withValues(alpha: 0.7);

      _layers.add(MountainLayer(
        vertices: vertices,
        color: color,
        speedFactor: 0.1 + layer * 0.05,
      ));
    }
  }

  void render(Canvas canvas, Size screenSize, double cameraZ) {
    final skyRect = Rect.fromLTWH(0, 0, screenSize.width, screenSize.height);
    final skyGradient = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          GameConstants.skyTop,
          GameConstants.skyBottom,
          GameConstants.skyBottom.withValues(alpha: 0.9),
          GameConstants.grassColor,
        ],
        stops: const [0.0, 0.5, 0.7, 1.0],
      ).createShader(skyRect);
    canvas.drawRect(skyRect, skyGradient);

    for (final layer in _layers) {
      final offsetX = (cameraZ * layer.speedFactor) % (12 * 15.0);

      final path = Path();
      bool first = true;
      for (final v in layer.vertices) {
        final x = v.dx - offsetX;

        if (x < -60) continue;
        if (x > screenSize.width + 60) continue;

        if (first) {
          path.moveTo(x, screenSize.height);
          path.lineTo(x, v.dy);
          first = false;
        } else {
          path.lineTo(x, v.dy);
        }
      }
      path.lineTo(screenSize.width + 60, screenSize.height);
      path.close();

      final mountainPaint = Paint()
        ..color = layer.color
        ..style = PaintingStyle.fill;

      canvas.drawPath(path, mountainPaint);
    }

    _renderStars(canvas, screenSize, cameraZ);
  }

  void _renderStars(Canvas canvas, Size screenSize, double cameraZ) {
    final seed = (cameraZ * 0.001).floor();
    final rng = Random(seed);
    for (int i = 0; i < 30; i++) {
      final x = rng.nextDouble() * screenSize.width;
      final y = rng.nextDouble() * screenSize.height * 0.4;
      final size = rng.nextDouble() * 1.5 + 0.5;
      final alpha = rng.nextDouble() * 0.3 + 0.1;

      canvas.drawCircle(
        Offset(x, y),
        size,
        Paint()..color = Colors.white.withValues(alpha: alpha),
      );
    }
  }
}
