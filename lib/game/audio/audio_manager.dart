import 'package:flame_audio/flame_audio.dart';

class AudioManager {
  bool _musicEnabled = true;
  bool _soundEnabled = true;
  bool _initialized = false;

  bool get musicEnabled => _musicEnabled;
  bool get soundEnabled => _soundEnabled;

  Future<void> init() async {
    if (_initialized) return;

    try {
      await FlameAudio.audioCache.loadAll([
        'bgm.mp3',
        'jump.wav',
        'coin.wav',
        'crash.wav',
        'click.wav',
      ]);
      _initialized = true;
    } catch (e) {
      // Assets might not exist yet - that's fine for now
      _initialized = false;
    }
  }

  void toggleMusic() {
    _musicEnabled = !_musicEnabled;
    if (!_musicEnabled) {
      FlameAudio.bgm.stop();
    } else {
      _playBgm();
    }
  }

  void toggleSound() {
    _soundEnabled = !_soundEnabled;
  }

  void _playBgm() {
    if (!_musicEnabled || !_initialized) return;
    try {
      FlameAudio.bgm.play('bgm.mp3', volume: 0.5);
    } catch (_) {}
  }

  void playJump() {
    if (!_soundEnabled || !_initialized) return;
    try {
      FlameAudio.play('jump.wav', volume: 0.7);
    } catch (_) {}
  }

  void playCoin() {
    if (!_soundEnabled || !_initialized) return;
    try {
      FlameAudio.play('coin.wav', volume: 0.8);
    } catch (_) {}
  }

  void playCrash() {
    if (!_soundEnabled || !_initialized) return;
    try {
      FlameAudio.play('crash.wav', volume: 1.0);
    } catch (_) {}
  }

  void playClick() {
    if (!_soundEnabled || !_initialized) return;
    try {
      FlameAudio.play('click.wav', volume: 0.6);
    } catch (_) {}
  }

  void startBgm() {
    _playBgm();
  }

  void stopBgm() {
    FlameAudio.bgm.stop();
  }

  void dispose() {
    FlameAudio.bgm.stop();
  }
}
