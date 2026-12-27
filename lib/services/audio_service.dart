import 'package:audioplayers/audioplayers.dart';

/// Plays short sound effects and background music for the Consistency game.
class AudioService {
  AudioService._internal();
  static final AudioService instance = AudioService._internal();

  final AudioPlayer _effects = AudioPlayer();
  final AudioPlayer _music = AudioPlayer();
  final Set<String> _loaded = <String>{};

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
      _music.play(AssetSource('assets/res/music/song18_0.mp3'));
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

  Future<void> load(String name, String path) async {
    _loaded.add(name);
  }

  Future<void> play(String name) async {
    if (!_soundsEnabled || !_loaded.contains(name)) return;
    await _effects.play(AssetSource('assets/res/sounds/$name.mp3'));
  }

  Future<void> stopMusic() => _music.stop();
  Future<void> dispose() async {
    await _effects.dispose();
    await _music.dispose();
  }
}
