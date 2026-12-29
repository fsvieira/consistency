import 'package:audioplayers/audioplayers.dart';

/// Plays short sound effects and background music for the Consistency game.
class AudioService {
  AudioService._internal();
  static final AudioService instance = AudioService._internal();

  final AudioPlayer _effects = AudioPlayer();
  final AudioPlayer _music = AudioPlayer();

  static final AudioContext effectsContext = AudioContext(
    android: AudioContextAndroid(audioFocus: AndroidAudioFocus.none),
  );

  bool _soundsEnabled = true;
  bool _musicEnabled = false;
  double _volume = 1.0;

  bool get soundsEnabled => _soundsEnabled;
  bool get musicEnabled => _musicEnabled;
  double get volume => _volume;

  void setSounds(bool value) => _soundsEnabled = value;

  void setMusic(bool value) {
    _musicEnabled = value;
    if (value) {
      _music.play(AssetSource('res/music/bookworm.mp3'));
      _music.setReleaseMode(ReleaseMode.loop);
    } else {
      _music.stop();
    }
  }

  void setVolume(double value) {
    _volume = value.clamp(0.0, 1.0);
    _effects.setVolume(_volume);
    _music.setVolume(_volume);
  }

  Future<void> play(String name) async {
    if (!_soundsEnabled) return;
    await _effects.play(
      AssetSource('res/sounds/$name.mp3'),
      ctx: effectsContext,
    );
  }

  Future<void> pauseMusic() => _music.pause();

  Future<void> resumeMusic() async {
    if (_musicEnabled) await _music.resume();
  }

  Future<void> stopMusic() => _music.stop();
  Future<void> dispose() async {
    await _effects.dispose();
    await _music.dispose();
  }
}
