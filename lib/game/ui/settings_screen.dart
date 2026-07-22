import 'dart:ui' show ImageFilter, Color, VoidCallback;

import 'package:flutter/material.dart' as m;

import '../utils/constants.dart';
import '../audio/audio_manager.dart';

class SettingsScreen extends m.StatelessWidget {
  final AudioManager audioManager;
  final VoidCallback onBack;

  const SettingsScreen({
    super.key,
    required this.audioManager,
    required this.onBack,
  });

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
          child: _buildGlassCard(
            child: m.Column(
              mainAxisSize: m.MainAxisSize.min,
              children: [
                const m.Text(
                  'SETTINGS',
                  style: m.TextStyle(
                    fontSize: 28,
                    fontWeight: m.FontWeight.bold,
                    color: m.Colors.white,
                    letterSpacing: 4,
                  ),
                ),
                const m.SizedBox(height: 28),
                _buildToggle(
                  icon: m.Icons.music_note_rounded,
                  label: 'Background Music',
                  value: audioManager.musicEnabled,
                  onToggle: (_) => audioManager.toggleMusic(),
                ),
                const m.SizedBox(height: 16),
                _buildToggle(
                  icon: m.Icons.volume_up_rounded,
                  label: 'Sound Effects',
                  value: audioManager.soundEnabled,
                  onToggle: (_) => audioManager.toggleSound(),
                ),
                const m.SizedBox(height: 32),
                _buildBackButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  m.Widget _buildToggle({
    required m.IconData icon,
    required String label,
    required bool value,
    required m.ValueChanged<bool> onToggle,
  }) {
    return m.Container(
      padding: const m.EdgeInsets.symmetric(
          horizontal: 16, vertical: 8),
      decoration: m.BoxDecoration(
        color: m.Colors.white.withValues(alpha: 0.05),
        borderRadius: m.BorderRadius.circular(12),
      ),
      child: m.Row(
        mainAxisSize: m.MainAxisSize.min,
        children: [
          m.Icon(icon, color: m.Colors.white70, size: 22),
          const m.SizedBox(width: 12),
          m.Text(
            label,
            style: const m.TextStyle(
              color: m.Colors.white,
              fontSize: 15,
            ),
          ),
          const m.SizedBox(width: 16),
          m.Switch(
            value: value,
            onChanged: onToggle,
            activeColor: GameConstants.accentColor,
            activeTrackColor: GameConstants.accentColor.withValues(alpha: 0.4),
          ),
        ],
      ),
    );
  }

  m.Widget _buildBackButton() {
    return m.GestureDetector(
      onTap: onBack,
      child: m.Container(
        padding: const m.EdgeInsets.symmetric(
            horizontal: 32, vertical: 12),
        decoration: m.BoxDecoration(
          color: m.Colors.white.withValues(alpha: 0.1),
          borderRadius: m.BorderRadius.circular(14),
          border: m.Border.all(
            color: m.Colors.white.withValues(alpha: 0.15),
          ),
        ),
        child: const m.Row(
          mainAxisSize: m.MainAxisSize.min,
          children: [
            m.Icon(
              m.Icons.arrow_back_rounded,
              color: m.Colors.white70,
              size: 20,
            ),
            m.SizedBox(width: 8),
            m.Text(
              'Back',
              style: m.TextStyle(
                color: m.Colors.white70,
                fontSize: 15,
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
}
