import 'package:audioplayers/audioplayers.dart';

/// Sound manager for playing audio effects
class SoundManager {
  static final SoundManager _instance = SoundManager._internal();
  factory SoundManager() => _instance;
  SoundManager._internal();

  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _soundEnabled = true;

  /// Enable or disable sounds
  void setSoundEnabled(bool enabled) {
    _soundEnabled = enabled;
  }

  /// Play correct answer sound
  Future<void> playCorrectSound() async {
    if (!_soundEnabled) return;
    
    try {
      // In a real app, you would play an actual sound file
      // await _audioPlayer.play(AssetSource('sounds/correct.mp3'));
    } catch (e) {
      print('Error playing correct sound: $e');
    }
  }

  /// Play incorrect answer sound
  Future<void> playIncorrectSound() async {
    if (!_soundEnabled) return;
    
    try {
      // In a real app, you would play an actual sound file
      // await _audioPlayer.play(AssetSource('sounds/incorrect.mp3'));
    } catch (e) {
      print('Error playing incorrect sound: $e');
    }
  }

  /// Play quiz complete sound
  Future<void> playCompleteSound() async {
    if (!_soundEnabled) return;
    
    try {
      // In a real app, you would play an actual sound file
      // await _audioPlayer.play(AssetSource('sounds/complete.mp3'));
    } catch (e) {
      print('Error playing complete sound: $e');
    }
  }

  /// Dispose audio player
  void dispose() {
    _audioPlayer.dispose();
  }
}
