import 'dart:async';

import 'package:flutter/material.dart';

import '../../services/call_vibration.dart';
import '../../services/consultation_audio.dart';
import '../../theme/design.dart';
import '../../widgets/assets.dart';
import '../../widgets/centered_label.dart';
import '../../widgets/toast.dart';

/// 시스템 전화 기능과 연결하지 않는 모의 수신 화면. 응답만 동작한다.
class IncomingCallPage extends StatefulWidget {
  const IncomingCallPage({super.key, this.createAudio});
  final ConsultationAudio Function()? createAudio;
  @override
  State<IncomingCallPage> createState() => _IncomingCallPageState();
}

class _IncomingCallPageState extends State<IncomingCallPage>
    with WidgetsBindingObserver {
  final vibration = CallVibration();
  bool _leaving = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncRinging();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => _syncRinging();

  /// 다른 화면이 위를 덮거나 앱이 비활성화되면 멈춘다. 복귀 시 수신 중일 때만 재개한다.
  void _syncRinging() {
    vibration.setRinging(
      !_leaving &&
          player == null &&
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed &&
          ModalRoute.isCurrentOf(context) == true,
    );
  }

  ConsultationAudio? player;
  StreamSubscription<void>? subscription;
  Future<void> answer() async {
    if (player != null || _leaving) return;
    vibration.setRinging(false);
    dismissToast();
    final audio = widget.createAudio?.call() ?? ConsultationAudio();
    setState(() => player = audio);
    // 응답 탭 한 번에 한 번만 재생하고 재생 완료 이벤트로만 자동 복귀한다.
    subscription = audio.completed.take(1).listen((_) {
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        dismissToast();
        Navigator.pop(context, true);
      }
    });
    try {
      await audio.play();
    } catch (e) {
      if (!mounted) return;
      await subscription?.cancel();
      await audio.dispose();
      if (!mounted) return;
      setState(() => player = null);
      _syncRinging();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('음성을 재생하지 못했습니다. 다시 응답해 주세요.')),
      );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    vibration.setRinging(false);
    subscription?.cancel();
    player?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope<bool>(
    onPopInvokedWithResult: (didPop, result) {
      if (didPop) {
        _leaving = true;
        vibration.setRinging(false);
      }
    },
    child: Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xff6b9fad), Color(0xff88b2a6)],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, bounds) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: bounds.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      SizedBox(height: bounds.maxHeight < 380 ? 24 : 76),
                      Text(
                        '진료 전화',
                        style: type(18, FontWeight.w500, Colors.white),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: CenteredLabel(
                          '010 - 3382 - 6949',
                          type(32, FontWeight.w600, Colors.white),
                        ),
                      ),
                      const Spacer(),
                      // 375 기준 좌우 56, 버튼 72. 작은 화면에서도 두 버튼의 간격은 확보한다.
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: (bounds.maxWidth * 56 / 375).clamp(
                            0,
                            110,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: player == null
                              ? MainAxisAlignment.spaceBetween
                              : MainAxisAlignment.center,
                          children: player == null
                              ? [
                                  CallButton('answer', '응답', onTap: answer),
                                  const CallButton('decline', '거절'),
                                ]
                              : [const CallButton('hangup', '')],
                        ),
                      ),
                      SizedBox(height: bounds.maxHeight < 380 ? 16 : 47),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class CallButton extends StatelessWidget {
  const CallButton(this.asset, this.label, {super.key, this.onTap});
  final String asset, label;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap ?? () => showToast(context),
    child: Column(
      children: [
        CircleAvatar(
          radius: 36,
          backgroundColor: label.isEmpty
              ? const Color(0xffe74f4a)
              : Colors.white,
          child: DesignIcon(asset, size: 40),
        ),
        const SizedBox(height: 4),
        Text(label, style: type(16, FontWeight.w400, Colors.white)),
      ],
    ),
  );
}
