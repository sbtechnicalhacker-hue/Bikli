import 'package:flutter_ringtone_player/flutter_ringtone_player.dart';

class SoundService {
  Future<void> playCorrect() async {
    await FlutterRingtonePlayer.playNotification();
  }

  Future<void> playIncorrect() async {
    await FlutterRingtonePlayer.playAlarm();
  }
}
