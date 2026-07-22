import 'dart:ui' show VoidCallback;

import 'package:flutter/material.dart' as m;

import '../utils/constants.dart';
import '../systems/scoring_system.dart';

class HudOverlay extends m.StatelessWidget {
  final ScoringSystem scoring;
  final VoidCallback? onPause;

  const HudOverlay({
    super.key,
    required this.scoring,
    this.onPause,
  });

  @override
  m.Widget build(m.BuildContext context) {
    return m.Stack(
      children: [
        // ─── TOP LEFT: Score number only ───
        m.Positioned(
          top: 44,
          left: 20,
          child: m.Column(
            crossAxisAlignment: m.CrossAxisAlignment.start,
            children: [
              m.Text(
                '${scoring.score}',
                style: const m.TextStyle(
                  fontSize: 52,
                  fontWeight: m.FontWeight.w900,
                  color: m.Colors.white,
                  letterSpacing: 2,
                  height: 0.95,
                  shadows: [
                    m.Shadow(
                      color: m.Colors.black26,
                      blurRadius: 8,
                      offset: m.Offset(0, 2),
                    ),
                  ],
                ),
              ),
              if (scoring.highScore > 0)
                m.Padding(
                  padding: const m.EdgeInsets.only(top: 2),
                  child: m.Text(
                    'BEST ${scoring.highScore}',
                    style: const m.TextStyle(
                      fontSize: 11,
                      fontWeight: m.FontWeight.w600,
                      color: GameConstants.textSecondaryColor,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
            ],
          ),
        ),

        // ─── TOP RIGHT: Coin icon + count ───
        m.Positioned(
          top: 44,
          right: 20,
          child: m.Row(
            mainAxisSize: m.MainAxisSize.min,
            children: [
              // Coin icon with glow
              m.Container(
                width: 32,
                height: 32,
                decoration: const m.BoxDecoration(
                  shape: m.BoxShape.circle,
                  color: GameConstants.coinColor,
                  boxShadow: [
                    m.BoxShadow(
                      color: GameConstants.coinColor,
                      blurRadius: 12,
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: const m.Center(
                  child: m.Icon(
                    m.Icons.stars_rounded,
                    color: m.Colors.black87,
                    size: 18,
                  ),
                ),
              ),
              const m.SizedBox(width: 8),
              m.Text(
                '${scoring.coins}',
                style: const m.TextStyle(
                  fontSize: 30,
                  fontWeight: m.FontWeight.w800,
                  color: GameConstants.coinColor,
                  letterSpacing: 1,
                  shadows: [
                    m.Shadow(
                      color: GameConstants.coinColor,
                      blurRadius: 10,
                      offset: m.Offset(0, 0),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // ─── PAUSE BUTTON (bottom-right) ───
        m.Positioned(
          bottom: 32,
          right: 20,
          child: m.GestureDetector(
            onTap: onPause,
            child: m.Container(
              width: 44,
              height: 44,
              decoration: m.BoxDecoration(
                color: m.Colors.white.withValues(alpha: 0.12),
                shape: m.BoxShape.circle,
                border: m.Border.all(
                  color: m.Colors.white.withValues(alpha: 0.2),
                  width: 1.5,
                ),
              ),
              child: const m.Center(
                child: m.Icon(
                  m.Icons.pause_rounded,
                  color: m.Colors.white,
                  size: 22,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
