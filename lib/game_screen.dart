import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'scene_projection.dart';
import 'game_object.dart';
import 'road_painter.dart';

// ─────────────────────────────────────────────────────────
// DUCK PAINTER — yellow waddling duck with head + body, 3D shading
// ─────────────────────────────────────────────────────────
class _DuckPainter extends CustomPainter {
  final double rotation; // waddling rotation/bobbing
  final double jumpHeight; // 0 = on ground, positive = in air

  _DuckPainter({this.rotation = 0, this.jumpHeight = 0});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // ── 1. Ground Shadow (scales with jump height) ──
    double shadowScale = (1.0 - (jumpHeight / 3.0)).clamp(0.25, 1.0);
    double shadowBlur = 4.0 + (jumpHeight * 8.0).clamp(0.0, 22.0);
    
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity( (0.28 * shadowScale).clamp(0.06, 0.28))
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, shadowBlur);
      
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w / 2, h * 0.93),
        width: w * 0.65 * shadowScale,
        height: h * 0.12 * shadowScale,
      ),
      shadowPaint,
    );

    // ── 2. Duck Waddling / Bobbing ──
    final double tilt = math.sin(rotation * 2.8) * 0.09;
    final double bob = math.sin(rotation * 5.6).abs() * 4.0;

    canvas.save();
    canvas.translate(0, bob);
    canvas.translate(w / 2, h * 0.64);
    canvas.rotate(tilt);
    canvas.translate(-w / 2, -h * 0.64);

    // ── 3. Base Ball (Duck Body with 3D spherical shading) ──
    final double bodyRadius = w * 0.33;
    final Offset bodyCenter = Offset(w / 2, h * 0.64);
    
    final bodyPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.35, -0.35),
        radius: 0.95,
        colors: const [
          Color(0xFFFFFFE0),
          Color(0xFFFFEB3B),
          Color(0xFFFBC02D),
          Color(0xFFE65100),
        ],
        stops: const [0.0, 0.45, 0.85, 1.0],
      ).createShader(Rect.fromCircle(center: bodyCenter, radius: bodyRadius));
      
    canvas.drawCircle(bodyCenter, bodyRadius, bodyPaint);

    // Specular shine on body
    canvas.drawCircle(
      Offset(bodyCenter.dx - bodyRadius * 0.3, bodyCenter.dy - bodyRadius * 0.3),
      bodyRadius * 0.18,
      Paint()..color = Colors.white.withOpacity( 0.3),
    );

    // 3D wing with drop-shadow effect
    final wingShadowPaint = Paint()
      ..color = const Color(0xFFE65100).withOpacity( 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w / 2 - bodyRadius * 0.05, h * 0.69),
        width: bodyRadius * 1.1,
        height: bodyRadius * 0.66,
      ),
      wingShadowPaint,
    );

    final wingPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.2, -0.2),
        radius: 1.0,
        colors: const [
          Color(0xFFFFF59D),
          Color(0xFFFFEE58),
          Color(0xFFFBC02D),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromCenter(
        center: Offset(w / 2 - bodyRadius * 0.1, h * 0.67),
        width: bodyRadius * 0.95,
        height: bodyRadius * 0.62,
      ));
      
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w / 2 - bodyRadius * 0.1, h * 0.67),
        width: bodyRadius * 0.95,
        height: bodyRadius * 0.62,
      ),
      wingPaint,
    );

    // ── 4. Neck / Body Joint Shadow ──
    final neckShadowPaint = Paint()
      ..color = const Color(0xFFF57F17).withOpacity( 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w / 2, h * 0.45),
        width: bodyRadius * 0.9,
        height: bodyRadius * 0.22,
      ),
      neckShadowPaint,
    );

    // ── 5. Top Ball (Duck Head with 3D Shading) ──
    final double headRadius = w * 0.25;
    final Offset headCenter = Offset(w / 2, h * 0.36);
    
    final headPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.35, -0.35),
        radius: 0.95,
        colors: const [
          Color(0xFFFFFFE0),
          Color(0xFFFFEB3B),
          Color(0xFFFBC02D),
          Color(0xFFE65100),
        ],
        stops: const [0.0, 0.4, 0.8, 1.0],
      ).createShader(Rect.fromCircle(center: headCenter, radius: headRadius));
      
    canvas.drawCircle(headCenter, headRadius, headPaint);

    canvas.drawCircle(
      Offset(headCenter.dx - headRadius * 0.32, headCenter.dy - headRadius * 0.35),
      headRadius * 0.22,
      Paint()..color = Colors.white.withOpacity( 0.4),
    );
    canvas.drawCircle(
      Offset(headCenter.dx - headRadius * 0.4, headCenter.dy - headRadius * 0.43),
      headRadius * 0.08,
      Paint()..color = Colors.white.withOpacity( 0.65),
    );

    // ── 6. Eyes (No smile, cute black 3D looking dots with glint) ──
    final eyePaint = Paint()..color = const Color(0xFF1E1E1E);
    final double eyeR = headRadius * 0.16;
    final Offset leftEye = Offset(w / 2 - headRadius * 0.36, h * 0.32);
    final Offset rightEye = Offset(w / 2 + headRadius * 0.36, h * 0.32);
    
    canvas.drawCircle(leftEye, eyeR, eyePaint);
    canvas.drawCircle(rightEye, eyeR, eyePaint);
    
    final eyeHighlightPaint = Paint()..color = Colors.white;
    canvas.drawCircle(
      Offset(leftEye.dx - eyeR * 0.3, leftEye.dy - eyeR * 0.3),
      eyeR * 0.38,
      eyeHighlightPaint,
    );
    canvas.drawCircle(
      Offset(rightEye.dx - eyeR * 0.3, rightEye.dy - eyeR * 0.3),
      eyeR * 0.38,
      eyeHighlightPaint,
    );
    canvas.drawCircle(
      Offset(leftEye.dx + eyeR * 0.3, leftEye.dy + eyeR * 0.3),
      eyeR * 0.15,
      eyeHighlightPaint..color = eyeHighlightPaint.color.withOpacity(0.5),
    );
    canvas.drawCircle(
      Offset(rightEye.dx + eyeR * 0.3, rightEye.dy + eyeR * 0.3),
      eyeR * 0.15,
      eyeHighlightPaint..color = eyeHighlightPaint.color.withOpacity(0.5),
    );

    // ── 7. Beak (Cute orange 3D beak, no smile) ──
    final upperBeakPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: const [
          Color(0xFFFFB74D),
          Color(0xFFFF9800),
          Color(0xFFE65100),
        ],
      ).createShader(Rect.fromCenter(
        center: Offset(w / 2, h * 0.39),
        width: headRadius * 0.72,
        height: headRadius * 0.3,
      ));

    final upperBeakPath = Path()
      ..moveTo(w / 2 - headRadius * 0.35, h * 0.39)
      ..quadraticBezierTo(w / 2, h * 0.35, w / 2 + headRadius * 0.35, h * 0.39)
      ..quadraticBezierTo(w / 2 + headRadius * 0.38, h * 0.42, w / 2, h * 0.44)
      ..quadraticBezierTo(w / 2 - headRadius * 0.38, h * 0.42, w / 2 - headRadius * 0.35, h * 0.39)
      ..close();
      
    final lowerBeakPaint = Paint()
      ..color = const Color(0xFFD84315);
      
    final lowerBeakPath = Path()
      ..moveTo(w / 2 - headRadius * 0.22, h * 0.43)
      ..quadraticBezierTo(w / 2, h * 0.43, w / 2 + headRadius * 0.22, h * 0.43)
      ..quadraticBezierTo(w / 2 + headRadius * 0.20, h * 0.47, w / 2, h * 0.48)
      ..quadraticBezierTo(w / 2 - headRadius * 0.20, h * 0.47, w / 2 - headRadius * 0.22, h * 0.43)
      ..close();

    final beakShadowPaint = Paint()
      ..color = const Color(0xFFBF360C).withOpacity( 0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w / 2, h * 0.45), width: headRadius * 0.6, height: headRadius * 0.08),
      beakShadowPaint,
    );

    canvas.drawPath(lowerBeakPath, lowerBeakPaint);
    canvas.drawPath(upperBeakPath, upperBeakPaint);
    
    canvas.drawPath(
      Path()
        ..moveTo(w / 2 - headRadius * 0.33, h * 0.40)
        ..quadraticBezierTo(w / 2, h * 0.41, w / 2 + headRadius * 0.33, h * 0.40),
      Paint()
        ..color = const Color(0xFF3E2723).withOpacity( 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DuckPainter oldDelegate) =>
      oldDelegate.rotation != rotation || oldDelegate.jumpHeight != jumpHeight;
}

// ─────────────────────────────────────────────────────────
// ENHANCED TREE PAINTER — bigger, more natural trees
// ─────────────────────────────────────────────────────────
class _TreePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity( 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w / 2, h * 0.94), width: w * 0.8, height: h * 0.08),
      shadowPaint,
    );

    // Trunk (thicker)
    final trunkPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: const [Color(0xFF6D4C41), Color(0xFF3E2723)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(w / 2, h * 0.74), width: w * 0.22, height: h * 0.55),
        const Radius.circular(4),
      ),
      trunkPaint,
    );

    // Foliage — more overlapping circles for fuller tree
    final foliageColors = [
      const Color(0xFF1B5E20),
      const Color(0xFF2E7D32),
      const Color(0xFF388E3C),
      const Color(0xFF43A047),
      const Color(0xFF4CAF50),
    ];

    // Bottom layer (larger, darker)
    canvas.drawCircle(
      Offset(w * 0.3, h * 0.42), w * 0.38,
      Paint()..color = foliageColors[0],
    );
    canvas.drawCircle(
      Offset(w * 0.7, h * 0.42), w * 0.38,
      Paint()..color = foliageColors[1],
    );
    canvas.drawCircle(
      Offset(w * 0.15, h * 0.48), w * 0.28,
      Paint()..color = foliageColors[0],
    );
    canvas.drawCircle(
      Offset(w * 0.85, h * 0.48), w * 0.28,
      Paint()..color = foliageColors[0],
    );

    // Mid layer
    canvas.drawCircle(
      Offset(w * 0.45, h * 0.30), w * 0.35,
      Paint()..color = foliageColors[2],
    );
    canvas.drawCircle(
      Offset(w * 0.25, h * 0.30), w * 0.30,
      Paint()..color = foliageColors[1],
    );
    canvas.drawCircle(
      Offset(w * 0.65, h * 0.30), w * 0.30,
      Paint()..color = foliageColors[2],
    );

    // Top layer (smaller, lighter)
    canvas.drawCircle(
      Offset(w * 0.42, h * 0.18), w * 0.32,
      Paint()..color = foliageColors[3],
    );

    // Tree top highlight
    canvas.drawCircle(
      Offset(w * 0.38, h * 0.12), w * 0.22,
      Paint()..color = foliageColors[4],
    );

    // Foliage outline for depth
    final outlinePaint = Paint()
      ..color = const Color(0xFF1B5E20).withOpacity( 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(Offset(w * 0.3, h * 0.42), w * 0.38, outlinePaint);
    canvas.drawCircle(Offset(w * 0.7, h * 0.42), w * 0.38, outlinePaint);
    canvas.drawCircle(Offset(w * 0.5, h * 0.30), w * 0.35, outlinePaint);

    // Light highlight on top foliage
    canvas.drawCircle(
      Offset(w * 0.38, h * 0.10), w * 0.12,
      Paint()..color = const Color(0xFF81C784).withOpacity( 0.35),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─────────────────────────────────────────────────────────
// BUSH PAINTER — denser, more natural bushes
// ─────────────────────────────────────────────────────────
class _BushPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity( 0.2)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w / 2, h * 0.88), width: w * 0.85, height: h * 0.1),
      shadowPaint,
    );

    // Bush body — rounded green shape with gradient
    final bushPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.0, -0.3),
        radius: 1.0,
        colors: const [
          Color(0xFF66BB6A),
          Color(0xFF388E3C),
          Color(0xFF1B5E20),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawOval(
      Rect.fromCenter(center: Offset(w / 2, h * 0.52), width: w * 0.90, height: h * 0.75),
      bushPaint,
    );

    // Overlapping ovals for natural shape
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.32, h * 0.58), width: w * 0.65, height: h * 0.70),
      Paint()..color = const Color(0xFF43A047).withOpacity( 0.6),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.68, h * 0.58), width: w * 0.65, height: h * 0.70),
      Paint()..color = const Color(0xFF2E7D32).withOpacity( 0.6),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.5, h * 0.40), width: w * 0.60, height: h * 0.50),
      Paint()..color = const Color(0xFF4CAF50).withOpacity( 0.4),
    );

    // Highlight
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.35, h * 0.32), width: w * 0.28, height: h * 0.18),
      Paint()..color = const Color(0xFF81C784).withOpacity( 0.35),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─────────────────────────────────────────────────────────
// OBSTACLE PAINTER — Jersey-style construction barrier (red + white chevron stripes, dark feet)
// Inspired by the provided Three.js barrier: extruded red body, white diagonal chevron stripes, dark feet
// ─────────────────────────────────────────────────────────
// ─────────────────────────────────────────────────────────
// OBSTACLE PAINTER — striped orange/white barricade with 2 stands
// ─────────────────────────────────────────────────────────
class _ObstaclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // ── 1. Ground Shadow ──
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity( 0.28)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w / 2, h * 0.92), width: w * 0.85, height: h * 0.08),
      shadowPaint,
    );

    // ── 2. Support Legs (2 stands) ──
    final legStrokePaint = Paint()
      ..color = const Color(0xFF424242)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.06
      ..strokeCap = StrokeCap.round;
      
    // Left stand (A-frame legs)
    canvas.drawLine(Offset(w * 0.20, h * 0.4), Offset(w * 0.12, h * 0.90), legStrokePaint);
    canvas.drawLine(Offset(w * 0.20, h * 0.4), Offset(w * 0.28, h * 0.90), legStrokePaint);
    
    // Right stand (A-frame legs)
    canvas.drawLine(Offset(w * 0.80, h * 0.4), Offset(w * 0.72, h * 0.90), legStrokePaint);
    canvas.drawLine(Offset(w * 0.80, h * 0.4), Offset(w * 0.88, h * 0.90), legStrokePaint);

    // Stand horizontal braces
    final bracePaint = Paint()
      ..color = const Color(0xFF303030)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.04;
    canvas.drawLine(Offset(w * 0.15, h * 0.70), Offset(w * 0.25, h * 0.70), bracePaint);
    canvas.drawLine(Offset(w * 0.75, h * 0.70), Offset(w * 0.85, h * 0.70), bracePaint);

    // ── 3. Main Stripe Board ──
    final boardRect = Rect.fromLTRB(w * 0.05, h * 0.22, w * 0.95, h * 0.55);
    final double stripeW = (w * 0.9) / 9;

    // Alternating Orange & White vertical stripes
    for (int i = 0; i < 9; i++) {
      final stripeRect = Rect.fromLTWH(w * 0.05 + i * stripeW, h * 0.22, stripeW, h * 0.33);
      final stripePaint = Paint()..color = (i % 2 == 0) ? const Color(0xFFFF6D00) : Colors.white;
      canvas.drawRect(stripeRect, stripePaint);
    }

    // Top highlight (3D edge)
    canvas.drawRect(
      Rect.fromLTRB(w * 0.05, h * 0.22, w * 0.95, h * 0.25),
      Paint()..color = Colors.white.withOpacity( 0.25),
    );

    // Bottom shadow
    canvas.drawRect(
      Rect.fromLTRB(w * 0.05, h * 0.52, w * 0.95, h * 0.55),
      Paint()..color = Colors.black.withOpacity( 0.18),
    );

    // Board border
    canvas.drawRect(
      boardRect,
      Paint()
        ..color = const Color(0xFF3E2723).withOpacity( 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─────────────────────────────────────────────────────────
// COIN PAINTER
// ─────────────────────────────────────────────────────────
class _CoinPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2);
    final radius = math.min(w, h) / 2 - 2;

    // Glow
    final glowPaint = Paint()
      ..color = const Color(0xFFFFD600).withOpacity( 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(center, radius + 4, glowPaint);

    // Outer ring
    canvas.drawCircle(
      center, radius,
      Paint()..color = const Color(0xFFFFB300),
    );

    // Inner circle
    canvas.drawCircle(
      center, radius * 0.8,
      Paint()..color = const Color(0xFFFFD600),
    );

    // Shine/highlight
    canvas.drawCircle(
      Offset(center.dx - radius * 0.25, center.dy - radius * 0.25),
      radius * 0.35,
      Paint()..color = const Color(0xFFFDE74C).withOpacity( 0.5),
    );

    // Dollar sign
    final textPainter = TextPainter(
      text: TextSpan(
        text: '\$',
        style: TextStyle(
          color: const Color(0xFFE65100),
          fontSize: radius * 1.1,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(center.dx - textPainter.width / 2, center.dy - textPainter.height / 2),
    );

    // Border
    canvas.drawCircle(
      center, radius,
      Paint()
        ..color = const Color(0xFFE65100).withOpacity( 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─────────────────────────────────────────────────────────
// MAIN GAME SCREEN
// ─────────────────────────────────────────────────────────
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late Ticker _ticker;
  Duration _lastTime = Duration.zero;

  double cameraAbsoluteZ = 0.0;
  double speed = 8.0;
  int score = 0;
  int coinsCollected = 0;
  bool isGameOver = false;
  bool isStarted = false;

  int currentLane = 0; // -1 (left), 0 (center), 1 (right)
  double playerX = 0.0;

  // ── Jumping ──
  bool isJumping = false;
  double jumpVelocity = 0.0;
  double playerY = 0.0; // positive = up (jumping)
  double ballRotation = 0.0;

  List<GameObject> objects = [];
  double lastSpawnZ = 10.0;

  // Lane spacing constants — REDUCED for mobile screen fit
  static const double laneSpacing = 0.9;
  static const double maxLaneX = 1.1;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void startGame() {
    setState(() {
      cameraAbsoluteZ = 0.0;
      speed = 12.0;
      score = 0;
      coinsCollected = 0;
      isGameOver = false;
      isStarted = true;
      currentLane = 0;
      playerX = 0.0;
      isJumping = false;
      jumpVelocity = 0.0;
      playerY = 0.0;
      ballRotation = 0.0;
      objects.clear();
      lastSpawnZ = 10.0;
      _lastTime = Duration.zero;
      _ticker.start();
    });
  }

  void _onTick(Duration elapsed) {
    if (_lastTime == Duration.zero) {
      _lastTime = elapsed;
      return;
    }
    double dt = (elapsed - _lastTime).inMilliseconds / 1000.0;
    _lastTime = elapsed;

    if (isGameOver) return;

    // Cap dt to prevent huge jumps
    if (dt > 0.05) dt = 0.05;

    const double gravity = 30.0;

    setState(() {
      // Move camera forward
      cameraAbsoluteZ += speed * dt;
      score = (cameraAbsoluteZ / 10).toInt();
      speed += dt * 0.12;

      // ── Ball rolling rotation (proportional to distance traveled) ──
      ballRotation += speed * dt * 0.8;

      // ── Jump physics ──
      if (isJumping) {
        playerY += jumpVelocity * dt;
        jumpVelocity -= gravity * dt;
        if (playerY <= 0) {
          playerY = 0;
          isJumping = false;
          jumpVelocity = 0;
        }
      }

      // ── Smooth lane movement with easing ──
      double targetX = currentLane * laneSpacing;
      if ((playerX - targetX).abs() < 0.01) {
        playerX = targetX;
      } else {
        playerX += (targetX - playerX) * 14.0 * dt;
      }

      // ── Clamp playerX to prevent going off-screen ──
      playerX = playerX.clamp(-maxLaneX, maxLaneX);

      // Spawn objects
      double maxVisualZ = 80.0;
      while (cameraAbsoluteZ + maxVisualZ > lastSpawnZ) {
        spawnRow(lastSpawnZ);
        lastSpawnZ += 12.0;
      }

      // Collision detection & cleanup
      double playerZ = cameraAbsoluteZ + 1.5;
      double collisionWidth = 1.0;
      List<GameObject> toRemove = [];

      for (var obj in objects) {
        if (obj.absoluteZ < cameraAbsoluteZ - 5.0) {
          toRemove.add(obj);
        } else {
          double zDist = (obj.absoluteZ - playerZ).abs();
          double xDist = (obj.worldX - playerX).abs();
          double collisionWidth = 0.7;

          if (obj.type == ObjectType.obstacle && zDist < 0.6) {
            if (xDist < collisionWidth) {
              // Crash only if the player is not jumping high enough (below the smaller barricade height of 0.4)
              if (playerY < 0.4) {
                isGameOver = true;
                _ticker.stop();
              }
            }
          } else if (obj.type == ObjectType.coin && zDist < 1.5) {
            if (xDist < collisionWidth) {
              coinsCollected++;
              score += 50;
              toRemove.add(obj);
            }
          }
        }
      }
      objects.removeWhere((obj) => toRemove.contains(obj));
    });
  }

  void spawnRow(double z) {
    final rand = math.Random();

    // ── Scenery: MUCH MORE trees & bushes (high density) ──
    // Left side scenery
    objects.add(GameObject(worldX: -6.5, worldY: 0, absoluteZ: z, type: ObjectType.tree));
    objects.add(GameObject(worldX: -4.2, worldY: 0, absoluteZ: z + 0.4, type: ObjectType.bush));
    objects.add(GameObject(worldX: -4.8, worldY: 0, absoluteZ: z + 1.2, type: ObjectType.bush));
    objects.add(GameObject(worldX: -5.6, worldY: 0, absoluteZ: z + 0.8, type: ObjectType.bush));
    objects.add(GameObject(worldX: -6.2, worldY: 0, absoluteZ: z + 1.8, type: ObjectType.bush));
    if (rand.nextDouble() > 0.3) {
      objects.add(GameObject(worldX: -7.5, worldY: 0, absoluteZ: z + 2.5, type: ObjectType.tree));
    }

    // Right side scenery
    objects.add(GameObject(worldX: 6.5, worldY: 0, absoluteZ: z + 2.0, type: ObjectType.tree));
    objects.add(GameObject(worldX: 4.2, worldY: 0, absoluteZ: z + 0.6, type: ObjectType.bush));
    objects.add(GameObject(worldX: 4.8, worldY: 0, absoluteZ: z + 1.4, type: ObjectType.bush));
    objects.add(GameObject(worldX: 5.6, worldY: 0, absoluteZ: z + 1.0, type: ObjectType.bush));
    objects.add(GameObject(worldX: 6.2, worldY: 0, absoluteZ: z + 2.2, type: ObjectType.bush));
    if (rand.nextDouble() > 0.3) {
      objects.add(GameObject(worldX: 7.5, worldY: 0, absoluteZ: z + 4.0, type: ObjectType.tree));
    }

    // Additional random bushes scattered on the sides
    for (int i = 0; i < 5; i++) {
      if (rand.nextDouble() > 0.2) {
        double side = rand.nextBool() ? -1.0 : 1.0;
        objects.add(GameObject(
          worldX: side * (3.5 + rand.nextDouble() * 3.5),
          worldY: 0,
          absoluteZ: z + 3.0 + rand.nextDouble() * 5.0,
          type: ObjectType.bush,
        ));
      }
    }

    // Obstacles on road (with reduced lane spacing)
    // The barricades should be small bit and can be in 3 lines (lanes) across the road.
    if (rand.nextDouble() > 0.3) {
      // Spawn barricade in a primary lane
      int lane = rand.nextInt(3) - 1;
      objects.add(GameObject(
        worldX: lane * laneSpacing,
        worldY: 0,
        absoluteZ: z + 2.0,
        type: ObjectType.obstacle,
      ));

      // Sometimes add a second barricade in another lane at the same Z or slightly offset
      if (rand.nextDouble() > 0.45) {
        int lane2 = (lane == 0) ? (rand.nextBool() ? -1 : 1) : 0;
        objects.add(GameObject(
          worldX: lane2 * laneSpacing,
          worldY: 0,
          absoluteZ: z + 2.0, // Same Z creates lines across the road
          type: ObjectType.obstacle,
        ));

        // Sometimes add a third barricade so you have a complete blockade across all 3 lanes, forcing a jump!
        if (rand.nextDouble() > 0.35) {
          int lane3 = -lane - lane2;
          objects.add(GameObject(
            worldX: lane3 * laneSpacing,
            worldY: 0,
            absoluteZ: z + 2.0,
            type: ObjectType.obstacle,
          ));
        }
      }
    }

    // Coins (with reduced lane spacing)
    if (rand.nextDouble() > 0.4) {
      int coinLane = rand.nextInt(3) - 1;
      int coinCount = rand.nextInt(3) + 1;
      for (int i = 0; i < coinCount; i++) {
        objects.add(GameObject(
          worldX: coinLane * laneSpacing,
          worldY: 0,
          absoluteZ: z + 5.5 + (i * 2.0),
          type: ObjectType.coin,
        ));
      }
    }
  }

  void onSwipeLeft() {
    if (!isStarted || isGameOver) return;
    if (currentLane > -1) currentLane--;
  }

  void onSwipeRight() {
    if (!isStarted || isGameOver) return;
    if (currentLane < 1) currentLane++;
  }

  void onJump() {
    if (!isStarted || isGameOver) return;
    if (!isJumping) {
      isJumping = true;
      jumpVelocity = 7.0;
    }
  }

  // ── Build Object Widgets ──

  Widget buildObject(GameObject obj, SceneProjection proj) {
    double relativeZ = obj.absoluteZ - cameraAbsoluteZ;
    if (relativeZ < 0.1) return const SizedBox.shrink();

    ProjectedPoint p = proj.project(obj.worldX, obj.worldY, relativeZ);

    // Check if object is on screen
    if (p.y < -200 || p.y > proj.screenSize.height + 200) {
      return const SizedBox.shrink();
    }

    Widget content;
    double baseWidth;
    double baseHeight;

    switch (obj.type) {
      case ObjectType.tree:
        baseWidth = 300; // BIGGER trees
        baseHeight = 480;
        content = SizedBox(
          width: baseWidth,
          height: baseHeight,
          child: CustomPaint(painter: _TreePainter()),
        );
        break;

      case ObjectType.bush:
        baseWidth = 130; // Slightly bigger bushes
        baseHeight = 100;
        content = SizedBox(
          width: baseWidth,
          height: baseHeight,
          child: CustomPaint(painter: _BushPainter()),
        );
        break;

      case ObjectType.obstacle:
        baseWidth = 90;
        baseHeight = 90;
        content = SizedBox(
          width: baseWidth,
          height: baseHeight,
          child: CustomPaint(painter: _ObstaclePainter()),
        );
        break;

      case ObjectType.coin:
        baseWidth = 65;
        baseHeight = 65;
        content = SizedBox(
          width: baseWidth,
          height: baseHeight,
          child: CustomPaint(painter: _CoinPainter()),
        );
        break;
    }

    double drawScale = p.scale * 3.0;
    if (drawScale < 0.05) return const SizedBox.shrink();

    return Positioned(
      left: p.x - (baseWidth / 2),
      top: p.y - baseHeight,
      width: baseWidth,
      height: baseHeight,
      child: Transform.scale(
        scale: drawScale,
        alignment: Alignment.bottomCenter,
        child: content,
      ),
    );
  }

  Widget buildPlayer(SceneProjection proj) {
    if (!isStarted && !isGameOver) return const SizedBox.shrink();

    double relativeZ = 1.5;
    ProjectedPoint p = proj.project(playerX, playerY, relativeZ);

    double baseWidth = 135;
    double baseHeight = 135;

    return Positioned(
      left: p.x - (baseWidth / 2),
      top: p.y - baseHeight,
      width: baseWidth,
      height: baseHeight,
      child: Transform.scale(
        scale: p.scale * 1.85,
        alignment: Alignment.bottomCenter,
        child: SizedBox(
          width: baseWidth,
          height: baseHeight,
          child: CustomPaint(
            painter: _DuckPainter(
              rotation: ballRotation,
              jumpHeight: playerY,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final paddingTop = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      body: Focus(
        autofocus: true,
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent && 
              (event.logicalKey == LogicalKeyboardKey.space ||
               event.logicalKey == LogicalKeyboardKey.arrowUp)) {
            onJump();
            return KeyEventResult.handled;
          }
          if (event is KeyDownEvent && 
              event.logicalKey == LogicalKeyboardKey.arrowLeft) {
            onSwipeLeft();
            return KeyEventResult.handled;
          }
          if (event is KeyDownEvent && 
              event.logicalKey == LogicalKeyboardKey.arrowRight) {
            onSwipeRight();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: GestureDetector(
          // Tap anywhere to jump (great for mobile!)
          onTap: () => onJump(),
          onHorizontalDragEnd: (details) {
            if (details.primaryVelocity == null) return;
            if (details.primaryVelocity! < -30) {
              onSwipeLeft();
            } else if (details.primaryVelocity! > 30) {
              onSwipeRight();
            }
          },
          child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth == 0) return Container();

            SceneProjection proj = SceneProjection(
              Size(constraints.maxWidth, constraints.maxHeight),
            );

            // Z-sort objects far to near
            List<GameObject> sortedObjects = List.from(objects);
            sortedObjects.sort((a, b) => b.absoluteZ.compareTo(a.absoluteZ));

            return Stack(
              children: [
                // ── Road & Environment ──
                CustomPaint(
                  painter: RoadPainter(
                    cameraAbsoluteZ: cameraAbsoluteZ,
                    proj: proj,
                    segmentLength: 2.0,
                    maxZ: 80.0,
                    laneSpacing: laneSpacing,
                  ),
                  size: Size.infinite,
                ),

                // ── Game Objects ──
                ...sortedObjects.map((obj) => buildObject(obj, proj)),

                // ── Player Ball ──
                buildPlayer(proj),

                // ── HUD Overlay ──
                // Score - Top Left
                Positioned(
                  top: paddingTop + 16,
                  left: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity( 0.5),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withOpacity( 0.2),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.emoji_events, color: Color(0xFFFFD600), size: 20),
                        const SizedBox(width: 8),
                        Text(
                          "$score",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Coin Count - Top Right
                Positioned(
                  top: paddingTop + 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity( 0.5),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFFFD600).withOpacity( 0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFFD600),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Text(
                              '\$',
                              style: TextStyle(
                                color: Color(0xFFE65100),
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "$coinsCollected",
                          style: const TextStyle(
                            color: Color(0xFFFFD600),
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Speed indicator - Bottom Left
                Positioned(
                  bottom: 32,
                  left: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity( 0.4),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "SPEED: ${speed.toInt()}",
                      style: TextStyle(
                        color: speed > 30 ? Colors.red[300] : Colors.white70,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                // Lane indicator - Bottom
                Positioned(
                  bottom: 32,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity( 0.4),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(3, (i) {
                          int laneIdx = i - 1;
                          bool active = currentLane == laneIdx;
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: active ? 14 : 8,
                            height: active ? 14 : 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: active
                                  ? const Color(0xFFFFCA28)
                                  : Colors.white.withOpacity( 0.3),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                ),

                // Jump hint (show briefly)
                if (isStarted && !isGameOver && !isJumping && playerY == 0)
                  Positioned(
                    bottom: 80,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity( 0.3),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          "Tap / Space to Jump",
                          style: TextStyle(
                            color: Colors.white.withOpacity( 0.5),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),

                // ── Start Screen ──
                if (!isStarted && !isGameOver)
                  Container(
                    color: Colors.black.withOpacity( 0.75),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Duck icon on start screen
                          Container(
                            width: 100,
                            height: 100,
                            margin: const EdgeInsets.only(bottom: 16),
                            child: CustomPaint(
                              painter: _DuckPainter(rotation: 0, jumpHeight: 0),
                            ),
                          ),
                          // Title
                          Text(
                            "DUCKY\nRUNNER",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: const Color(0xFFFFCA28),
                              fontSize: 48,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 4,
                              height: 1.1,
                              shadows: const [
                                Shadow(color: Colors.black87, blurRadius: 8, offset: Offset(0, 4)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 48),
                          ElevatedButton(
                            onPressed: startGame,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFFCA28),
                              padding: const EdgeInsets.symmetric(horizontal: 56, vertical: 18),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                              elevation: 8,
                              shadowColor: const Color(0xFFFFCA28).withOpacity( 0.4),
                            ),
                            child: const Text(
                              "Start Game",
                              style: TextStyle(
                                fontFamily: 'Geist',
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A1A1A),
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            "Collect coins. Avoid obstacles.",
                            style: TextStyle(
                              color: Colors.white.withOpacity( 0.4),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // ── Game Over Screen ──
                if (isGameOver)
                  Container(
                    color: Colors.black.withOpacity( 0.8),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            "CRASHED!",
                            style: TextStyle(
                              color: Color(0xFFFF1744),
                              fontSize: 56,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 4,
                              shadows: [
                                Shadow(color: Colors.black87, blurRadius: 12, offset: Offset(0, 4)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity( 0.1),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              children: [
                                const Text(
                                  "FINAL SCORE",
                                  style: TextStyle(
                                    color: Colors.white54,
                                    fontSize: 14,
                                    letterSpacing: 3,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "$score",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 48,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 20,
                                      height: 20,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFFFD600),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Center(
                                        child: Text('\$', style: TextStyle(color: Color(0xFFE65100), fontSize: 12, fontWeight: FontWeight.bold)),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      "$coinsCollected coins collected",
                                      style: const TextStyle(
                                        color: Color(0xFFFFD600),
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 40),
                          ElevatedButton(
                            onPressed: startGame,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFFCA28),
                              padding: const EdgeInsets.symmetric(horizontal: 56, vertical: 18),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                              elevation: 8,
                              shadowColor: const Color(0xFFFFCA28).withOpacity( 0.4),
                            ),
                            child: const Text(
                              "Play Again",
                              style: TextStyle(
                                fontFamily: 'Geist',
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A1A1A),
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    ));
  }
}
