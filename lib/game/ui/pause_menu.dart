import 'dart:ui' show ImageFilter, VoidCallback;

import 'package:flutter/material.dart' as m;

import '../utils/constants.dart';

class PauseMenu extends m.StatelessWidget {
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onHome;

  const PauseMenu({
    super.key,
    required this.onResume,
    required this.onRestart,
    required this.onHome,
  });

  @override
  m.Widget build(m.BuildContext context) {
    return m.Stack(
      children: [
        m.Positioned.fill(
          child: m.BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
            child: m.Container(
              color: m.Colors.black.withValues(alpha: 0.4),
            ),
          ),
        ),
        m.Center(
          child: _buildGlassCard(
            child: m.Column(
              mainAxisSize: m.MainAxisSize.min,
              children: [
                const m.Text(
                  'PAUSED',
                  style: m.TextStyle(
                    fontSize: 36,
                    fontWeight: m.FontWeight.bold,
                    color: m.Colors.white,
                    letterSpacing: 6,
                  ),
                ),
                const m.SizedBox(height: 32),
                _buildMenuButton(
                  icon: m.Icons.play_arrow_rounded,
                  label: 'Resume',
                  onTap: onResume,
                ),
                const m.SizedBox(height: 12),
                _buildMenuButton(
                  icon: m.Icons.refresh_rounded,
                  label: 'Restart',
                  onTap: onRestart,
                ),
                const m.SizedBox(height: 12),
                _buildMenuButton(
                  icon: m.Icons.home_rounded,
                  label: 'Home',
                  onTap: onHome,
                ),
              ],
            ),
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
  }) {
    return m.GestureDetector(
      onTap: onTap,
      child: m.Container(
        width: 200,
        padding: const m.EdgeInsets.symmetric(
            horizontal: 20, vertical: 14),
        decoration: m.BoxDecoration(
          color: m.Colors.white.withValues(alpha: 0.1),
          borderRadius: m.BorderRadius.circular(14),
          border: m.Border.all(
            color: m.Colors.white.withValues(alpha: 0.15),
          ),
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
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
