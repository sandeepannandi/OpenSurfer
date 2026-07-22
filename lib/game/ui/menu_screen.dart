import 'dart:ui' show ImageFilter, Color, VoidCallback, Offset;

import 'package:flutter/material.dart' as m;

import '../utils/constants.dart';

class MenuScreen extends m.StatefulWidget {
  final VoidCallback onPlay;
  final VoidCallback onSettings;

  const MenuScreen({
    super.key,
    required this.onPlay,
    required this.onSettings,
  });

  @override
  m.State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends m.State<MenuScreen>
    with m.SingleTickerProviderStateMixin {
  late m.AnimationController _animController;
  late m.Animation<double> _fadeIn;
  late m.Animation<Offset> _slideUp;

  @override
  void initState() {
    super.initState();
    _animController = m.AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _fadeIn = m.CurveTween(curve: m.Curves.easeOut).animate(_animController);
    _slideUp = m.Tween<Offset>(
      begin: const Offset(0, 0.3),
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
    return m.Scaffold(
      backgroundColor: m.Colors.transparent,
      body: m.Container(
        decoration: const m.BoxDecoration(
          gradient: m.LinearGradient(
            begin: m.Alignment.topCenter,
            end: m.Alignment.bottomCenter,
            colors: [
              GameConstants.skyTop,
              GameConstants.skyBottom,
              Color(0xFF0d1117),
            ],
          ),
        ),
        child: m.Center(
          child: m.FadeTransition(
            opacity: _fadeIn,
            child: m.SlideTransition(
              position: _slideUp,
              child: m.Column(
                mainAxisSize: m.MainAxisSize.min,
                children: [
                  _buildTitle(),
                  const m.SizedBox(height: 60),
                  _buildPlayButton(),
                  const m.SizedBox(height: 20),
                  _buildSettingsButton(),
                  const m.SizedBox(height: 40),
                  const m.Text(
                    'v1.0.0',
                    style: m.TextStyle(
                      color: GameConstants.textSecondaryColor,
                      fontSize: 12,
                      letterSpacing: 2,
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

  m.Widget _buildTitle() {
    return m.Column(
      children: [
        m.Container(
          width: 80,
          height: 80,
          decoration: m.BoxDecoration(
            color: GameConstants.glassBg,
            borderRadius: m.BorderRadius.circular(24),
            border: m.Border.all(color: GameConstants.glassBorder),
          ),
          child: const m.Center(
            child: m.Icon(
              m.Icons.directions_run_rounded,
              color: GameConstants.accentColor,
              size: 48,
            ),
          ),
        ),
        const m.SizedBox(height: 24),
        const m.Text(
          'OpenSurfer',
          style: m.TextStyle(
            fontSize: 48,
            fontWeight: m.FontWeight.bold,
            color: m.Colors.white,
            letterSpacing: 4,
          ),
        ),
        const m.SizedBox(height: 8),
        m.Text(
          'Endless Runner',
          style: m.TextStyle(
            fontSize: 16,
            color: GameConstants.textSecondaryColor,
            letterSpacing: 6,
            fontWeight: m.FontWeight.w300,
          ),
        ),
      ],
    );
  }

  m.Widget _buildPlayButton() {
    return m.GestureDetector(
      onTap: widget.onPlay,
      child: m.Container(
        width: 220,
        height: 56,
        decoration: m.BoxDecoration(
          gradient: const m.LinearGradient(
            colors: [GameConstants.accentColor, Color(0xFF651fff)],
          ),
          borderRadius: m.BorderRadius.circular(28),
          boxShadow: [
            m.BoxShadow(
              color: GameConstants.accentColor.withValues(alpha: 0.4),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        ),
        child: m.Row(
          mainAxisAlignment: m.MainAxisAlignment.center,
          children: [
            const m.Icon(
              m.Icons.play_arrow_rounded,
              color: m.Colors.white,
              size: 32,
            ),
            const m.SizedBox(width: 8),
            m.Text(
              'PLAY',
              style: m.TextStyle(
                fontSize: 20,
                fontWeight: m.FontWeight.bold,
                color: m.Colors.white,
                letterSpacing: 3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  m.Widget _buildSettingsButton() {
    return m.GestureDetector(
      onTap: widget.onSettings,
      child: _buildGlassCard(
        child: m.Row(
          mainAxisSize: m.MainAxisSize.min,
          children: const [
            m.Icon(
              m.Icons.settings_rounded,
              color: m.Colors.white70,
              size: 20,
            ),
            m.SizedBox(width: 8),
            m.Text(
              'Settings',
              style: m.TextStyle(
                color: m.Colors.white70,
                fontSize: 14,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  m.Widget _buildGlassCard({required m.Widget child}) {
    return m.ClipRRect(
      borderRadius: m.BorderRadius.circular(16),
      child: m.BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: m.Container(
          padding: const m.EdgeInsets.symmetric(
              horizontal: 24, vertical: 12),
          decoration: m.BoxDecoration(
            color: GameConstants.glassBg,
            borderRadius: m.BorderRadius.circular(16),
            border: m.Border.all(color: GameConstants.glassBorder),
          ),
          child: child,
        ),
      ),
    );
  }
}
