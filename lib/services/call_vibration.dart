import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// 모의 전화 수신에만 사용한다. Android는 시스템 진동 패턴을,
/// iOS는 시스템이 제공하는 짧은 진동을 일정 간격으로 반복한다.
class CallVibration {
  static const channel = MethodChannel('prototype/call_vibration');
  Timer? _iosTimer;
  bool _active = false;

  void setRinging(bool enabled) {
    if (kIsWeb || enabled == _active) return;
    _active = enabled;
    _iosTimer?.cancel();
    if (defaultTargetPlatform == TargetPlatform.android) {
      unawaited(_invoke(enabled ? 'start' : 'stop'));
    } else if (defaultTargetPlatform == TargetPlatform.iOS && enabled) {
      unawaited(_invoke('pulse'));
      _iosTimer = Timer.periodic(
        const Duration(milliseconds: 2400),
        (_) => unawaited(_invoke('pulse')),
      );
    }
  }

  // 진동 장치나 플러그인이 없어도 응답 및 음성 재생은 계속 가능하다.
  Future<void> _invoke(String command) async {
    try {
      if (command == 'pulse') {
        await HapticFeedback.vibrate();
      } else {
        await channel.invokeMethod<void>(command);
      }
    } on MissingPluginException {
      return;
    } on PlatformException catch (e) {
      debugPrint('전화 진동을 사용할 수 없습니다. ${e.code}');
    }
  }
}
