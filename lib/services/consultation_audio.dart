import 'package:audioplayers/audioplayers.dart';

/// 진료 음성을 바꿀 때는 assets/audio 파일과 아래 경로를 함께 수정한다.
/// 고정 길이 타이머를 쓰지 않아 WAV 길이가 달라져도 마지막 문장까지 들린다.
class ConsultationAudio {
  final _player = AudioPlayer();
  static const asset = 'audio/consultation.wav';
  Stream<void> get completed => _player.onPlayerComplete;
  Future<void> play() => _player.play(AssetSource(asset));
  Future<void> dispose() => _player.dispose();
}
