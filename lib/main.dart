import 'dart:ui' show Color;

import 'package:flutter/material.dart' as m;
import 'package:flutter/services.dart';
import 'package:flame/game.dart' as flame_game;

import 'game/endless_runner_game.dart';
import 'game/ui/hud_overlay.dart';
import 'game/ui/menu_screen.dart';
import 'game/ui/pause_menu.dart';
import 'game/ui/game_over_screen.dart';
import 'game/ui/settings_screen.dart';
import 'game/utils/constants.dart';

void main() {
  m.WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Color(0x00000000),
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: Color(0xFF000000),
  ));

  m.runApp(const OpenSurferApp());
}

class OpenSurferApp extends m.StatefulWidget {
  const OpenSurferApp({super.key});

  @override
  m.State<OpenSurferApp> createState() => _OpenSurferAppState();
}

class _OpenSurferAppState extends m.State<OpenSurferApp> {
  final EndlessRunnerGame _game = EndlessRunnerGame();
  late GameState _currentState;
  final m.FocusNode _focusNode = m.FocusNode();

  @override
  void initState() {
    super.initState();
    _currentState = _game.state;
    _game.onStateChanged = (newState) {
      if (mounted) {
        setState(() {
          _currentState = newState;
        });
      }
    };
  }

  @override
  void dispose() {
    _game.audioManager.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent) {
      _game.inputSystem.onKeyDown(event.logicalKey);
    } else if (event is KeyUpEvent) {
      _game.inputSystem.onKeyUp(event.logicalKey);
    }
  }

  @override
  m.Widget build(m.BuildContext context) {
    return m.MaterialApp(
      title: 'OpenSurfer',
      debugShowCheckedModeBanner: false,
      theme: m.ThemeData.dark().copyWith(
        scaffoldBackgroundColor: m.Colors.black,
      ),
      home: m.KeyboardListener(
        focusNode: _focusNode,
        autofocus: true,
        includeSemantics: false,
        onKeyEvent: _onKeyEvent,
        child: m.Stack(
          children: [
            m.GestureDetector(
              onTapDown: (details) {
                _game.inputSystem.onPointerDown(details.localPosition);
              },
              onTapUp: (details) {
                _game.inputSystem.onPointerUp(details.localPosition);
                _game.inputSystem.onTap();
              },
              child: flame_game.GameWidget(
                game: _game,
              ),
            ),

            if (_currentState == GameState.playing)
              HudOverlay(
                scoring: _game.scoringSystem,
                onPause: () => _game.pauseGame(),
              ),

            if (_currentState == GameState.paused)
              PauseMenu(
                onResume: () => _game.resumeGame(),
                onRestart: () => _game.startGame(),
                onHome: () => _game.goToMenu(),
              ),

            if (_currentState == GameState.gameOver)
              GameOverScreen(
                scoring: _game.scoringSystem,
                isNewHighScore: _game.isNewHighScore,
                onRestart: () => _game.startGame(),
                onHome: () => _game.goToMenu(),
              ),

            if (_currentState == GameState.menu)
              MenuScreen(
                onPlay: () => _game.startGame(),
                onSettings: () => _game.goToSettings(),
              ),

            if (_currentState == GameState.settings)
              SettingsScreen(
                audioManager: _game.audioManager,
                onBack: () => _game.goToMenu(),
              ),
          ],
        ),
      ),
    );
  }
}
