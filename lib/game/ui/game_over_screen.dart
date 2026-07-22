import 'dart:ui' show ImageFilter, Color, VoidCallback, Offset;

import 'package:flutter/material.dart' as m;

import '../utils/constants.dart';
import '../systems/scoring_system.dart';

class GameOverScreen extends m.StatefulWidget {
  final ScoringSystem scoring;
  final bool isNewHighScore;
  final VoidCallback onRestart;
  final VoidCallback onHome;

  const GameOverScreen({
    super.key,
    required this.scoring,
    required this.isNewHighScore,
    required this.onRestart,
    required this.onHome,
  });

  @override
  m.State<GameOverScreen> createState() => _GameOverScreenState();
}

class _GameOverScreenState extends m.State<GameOverScreen>
    with m.SingleTickerProviderStateMixin {
  late m.AnimationController _animController;
  late m.Animation<double> _fadeIn;
  late m.Animation<Offset> _slideUp;

  @override
  void initState() {
    super.initState();
    _animController = m.AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeIn = m.CurveTween(curve: m.Curves.easeOut).animate(_animController);
    _slideUp = m.Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(m.CurveTween(curve: m.Curves.easeOutBack).animate(_animController));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  m.Widget build(m.BuildContext context) {
    return m.Stack(
      children: [
        m.Positioned.fill(
          child: m.BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: m.Container(
              color: m.Colors.black.withValues(alpha: 0.5),
            ),
          ),
        ),
        m.Center(
          child: m.FadeTransition(
            opacity: _fadeIn,
            child: m.SlideTransition(
              position: _slideUp,
              child: _buildContent(),
            ),
          ),
        ),
      ],
    );
  }

  m.Widget _buildContent() {
    return _buildGlassCard(
      child: m.Column(
        mainAxisSize: m.MainAxisSize.min,
        children: [
          const m.Text(
            'GAME OVER',
            style: m.TextStyle(
              fontSize: 36,
              fontWeight: m.FontWeight.bold,
              color: m.Colors.white,
              letterSpacing: 6,
            ),
          ),
          const m.SizedBox(height: 24),

          if (widget.isNewHighScore)
            m.Container(
              padding: const m.EdgeInsets.symmetric(
                  horizontal: 16, vertical: 6),
              decoration: m.BoxDecoration(
                gradient: const m.LinearGradient(
                  colors: [GameConstants.coinColor, Color(0xFFFFA000)],
                ),
                borderRadius: m.BorderRadius.circular(20),
              ),
              child: const m.Text(
                'NEW HIGH SCORE!',
                style: m.TextStyle(
                  fontSize: 14,
                  fontWeight: m.FontWeight.bold,
                  color: m.Colors.black87,
                  letterSpacing: 2,
                ),
              ),
            ),
          if (widget.isNewHighScore) const m.SizedBox(height: 20),

          _buildScoreRow('SCORE', '${widget.scoring.score}',
              GameConstants.textColor, 36),
          const m.SizedBox(height: 12),
          _buildScoreRow('DISTANCE', '${(widget.scoring.distance / 10).toStringAsFixed(0)}m',
              GameConstants.textSecondaryColor, 18),
          const m.SizedBox(height: 8),
          _buildScoreRow(
              'COINS', '${widget.scoring.coins}', GameConstants.coinColor, 18),
          const m.SizedBox(height: 8),
          _buildScoreRow('BEST', '${widget.scoring.highScore}',
              GameConstants.textSecondaryColor, 18),

          const m.SizedBox(height: 32),

          _buildMenuButton(
            icon: m.Icons.refresh_rounded,
            label: 'Play Again',
            onTap: widget.onRestart,
            primary: true,
          ),
          const m.SizedBox(height: 12),
          _buildMenuButton(
            icon: m.Icons.home_rounded,
            label: 'Home',
            onTap: widget.onHome,
            primary: false,
          ),
        ],
      ),
    );
  }

  m.Widget _buildScoreRow(
      String label, String value, Color color, double size) {
    return m.Row(
      mainAxisSize: m.MainAxisSize.min,
      children: [
        m.Text(
          label,
          style: m.TextStyle(
            fontSize: 14,
            color: GameConstants.textSecondaryColor,
            letterSpacing: 2,
            fontWeight: m.FontWeight.w500,
          ),
        ),
        const m.SizedBox(width: 16),
        m.Text(
          value,
          style: m.TextStyle(
            fontSize: size,
            fontWeight: m.FontWeight.bold,
            color: color,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  m.Widget _buildGlassCard({required m.Widget child}) {
    return m.ClipRRect(
      borderRadius: m.BorderRadius.circular(24),
      child: m.BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: m.Container(
          padding: const m.EdgeInsets.all(32),
          decoration: m.BoxDecoration(
            color: GameConstants.glassBg,
            borderRadius: m.BorderRadius.circular(24),
            border: m.Border.all(color: GameConstants.glassBorder, width: 1.5),
          ),
          child: child,
        ),
      ),
    );
  }

  m.Widget _buildMenuButton({
    required m.IconData icon,
    required String label,
    required VoidCallback onTap,
    required bool primary,
  }) {
    return m.GestureDetector(
      onTap: onTap,
      child: m.Container(
        width: 220,
        padding: const m.EdgeInsets.symmetric(
            horizontal: 24, vertical: 14),
        decoration: m.BoxDecoration(
          gradient: primary
              ? const m.LinearGradient(
                  colors: [GameConstants.accentColor, Color(0xFF651fff)])
              : null,
          color: primary
              ? null
              : m.Colors.white.withValues(alpha: 0.1),
          borderRadius: m.BorderRadius.circular(14),
          border: m.Border.all(
            color: primary
                ? m.Colors.transparent
                : m.Colors.white.withValues(alpha: 0.15),
          ),
          boxShadow: primary
              ? [
                  m.BoxShadow(
                    color: GameConstants.accentColor.withValues(alpha: 0.4),
                    blurRadius: 15,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: m.Row(
          mainAxisSize: m.MainAxisSize.min,
          children: [
            m.Icon(icon, color: m.Colors.white, size: 22),
            const m.SizedBox(width: 12),
            m.Text(
              label,
              style: const m.TextStyle(
                fontSize: 16,
                fontWeight: m.FontWeight.w600,
                color: m.Colors.white,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
