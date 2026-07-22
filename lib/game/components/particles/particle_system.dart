import 'dart:math';
import 'dart:ui';

import '../../utils/constants.dart';

class Particle {
  double x, y;
  double vx, vy;
  double life;
  double maxLife;
  double size;
  Color color;
  bool active;

  Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.life,
    required this.maxLife,
    required this.size,
    required this.color,
    this.active = true,
  });

  double get alpha => (life / maxLife).clamp(0.0, 1.0);

  bool get expired => life <= 0;
}

class ParticleSystem {
  final List<Particle> _particles = [];
  static const int _maxParticles = 200;

  void emitDust(double x, double y, int count) {
    final rng = Random();
    for (int i = 0; i < count && _particles.length < _maxParticles; i++) {
      _addParticle(Particle(
        x: x + rng.nextDouble() * 10 - 5,
        y: y + rng.nextDouble() * 5,
        vx: rng.nextDouble() * 20 - 10,
        vy: rng.nextDouble() * 10 + 5,
        life: 0.5 + rng.nextDouble() * 0.5,
        maxLife: 1.0,
        size: 2.0 + rng.nextDouble() * 3.0,
        color: const Color(0xFF8B7355).withValues(alpha: 0.6),
      ));
    }
  }

  void emitCoinSparkle(double x, double y, int count) {
    final rng = Random();
    for (int i = 0; i < count && _particles.length < _maxParticles; i++) {
      final angle = rng.nextDouble() * 2 * pi;
      final speed = 30 + rng.nextDouble() * 60;
      _addParticle(Particle(
        x: x,
        y: y,
        vx: cos(angle) * speed,
        vy: sin(angle) * speed - 30,
        life: 0.6 + rng.nextDouble() * 0.4,
        maxLife: 1.0,
        size: 3.0 + rng.nextDouble() * 4.0,
        color: GameConstants.coinColor,
      ));
    }
  }

  void emitJumpParticles(double x, double y, int count) {
    final rng = Random();
    for (int i = 0; i < count && _particles.length < _maxParticles; i++) {
      _addParticle(Particle(
        x: x + rng.nextDouble() * 8 - 4,
        y: y,
        vx: rng.nextDouble() * 30 - 15,
        vy: rng.nextDouble() * 20 + 10,
        life: 0.3 + rng.nextDouble() * 0.3,
        maxLife: 0.6,
        size: 3.0 + rng.nextDouble() * 3.0,
        color: const Color(0xFF8B7355),
      ));
    }
  }

  void emitDeathParticles(double x, double y, int count) {
    final rng = Random();
    for (int i = 0; i < count && _particles.length < _maxParticles; i++) {
      final angle = rng.nextDouble() * 2 * pi;
      final speed = 50 + rng.nextDouble() * 150;
      _addParticle(Particle(
        x: x + rng.nextDouble() * 10 - 5,
        y: y + rng.nextDouble() * 10 - 5,
        vx: cos(angle) * speed,
        vy: sin(angle) * speed - 50,
        life: 0.8 + rng.nextDouble() * 0.6,
        maxLife: 1.4,
        size: 4.0 + rng.nextDouble() * 6.0,
        color: GameConstants.penguinBody,
      ));
    }
  }

  void _addParticle(Particle p) {
    if (_particles.length >= _maxParticles) {
      // Recycle oldest particle
      _particles.sort((a, b) => a.life.compareTo(b.life));
      _particles.removeAt(0);
    }
    _particles.add(p);
  }

  void update(double dt) {
    for (final p in _particles) {
      if (!p.active || p.expired) continue;
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      p.vy += 100 * dt; // Gravity
      p.life -= dt;
      p.size *= (1 - dt * 0.5);
    }
    _particles.removeWhere((p) => p.expired);
  }

  void render(Canvas canvas) {
    for (final p in _particles) {
      if (!p.active || p.expired) continue;
      final paint = Paint()
        ..color = p.color.withValues(alpha: p.alpha)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
      canvas.drawCircle(Offset(p.x, p.y), p.size.clamp(0.5, 10), paint);
    }
  }

  void clear() {
    _particles.clear();
  }
}
