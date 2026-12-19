import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/clinic.dart';
import '../../services/consultation_audio.dart';
import '../../services/notifications.dart';
import '../../theme/design.dart';
import '../../widgets/assets.dart';
import '../../widgets/toast.dart';
import '../call/incoming_call_page.dart';
import '../complete/final_page.dart';
import '../consultation/consultation_page.dart';
import '../pharmacy/prescription_page.dart';
import 'widgets/home_cards.dart';
import 'widgets/notice_banner.dart';

/// 홈이 진료와 조제 흐름의 시작점이며 각 페이지의 반환값으로 진행한다.
class HomePage extends StatefulWidget {
  const HomePage({super.key, this.notifications, this.createAudio});
  final ConsultationAudio Function()? createAudio;
  final ClinicNotifications? notifications;
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final notifications = widget.notifications ?? ClinicNotifications();
  late final Future<void> initialization;
  final scroll = ScrollController();
  // 모의 전화와 알림의 대기 시간을 따로 관리한다.
  static const callDelay = Duration(seconds: 3);
  static const noticeDelay = Duration(seconds: 5);
  // pending은 홈에 표시할 카드, busy는 화면 이동과 대기 중 중복 탭을 막는 잠금이다.
  Notice? pending;
  Notice? scheduled;
  bool busy = false;
  Timer? timer;
  @override
  void initState() {
    super.initState();
    initialization = initNotifications();
  }

  Future<void> initNotifications() async {
    try {
      final launch = await notifications.initialize(openNotice);
      if (!mounted) return;
      // 홈 최초 진입 시 한 번만 요청한다. 신청을 반복해도 다시 묻지 않는다.
      try {
        await notifications.requestPermission();
      } catch (e) {
        debugPrint('알림 권한 오류 $e');
      }
      // 앱이 종료된 상태에서 기기 알림으로 실행한 경우만 대기 단계를 복원한다.
      if (launch != null && mounted && !busy && pending == null) {
        pending = launch;
        await openNotice(launch);
      }
    } catch (e) {
      debugPrint('알림 초기화 실패 $e');
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    dismissToast();
    scroll.dispose();
    super.dispose();
  }

  Future<bool> push(Widget page) async =>
      await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => page),
      ) ??
      false;
  Future<void> start([String? category]) async {
    if (busy || pending != null) {
      showToast(context, pending == null ? '잠시만 기다려 주세요.' : '알림을 확인해 주세요.');
      return;
    }
    final initial = category == null ? null : departmentForCategory(category);
    if (category != null && initial == null) {
      showToast(context);
      return;
    }
    busy = true;
    dismissToast();
    await initialization;
    if (!mounted) return;
    // 신청 화면의 확인 버튼만 true를 반환한다. 뒤로 가기로 취소하면 전화가 오지 않는다.
    final confirmed = await push(
      ConsultationPage(
        initial: initial,
        onDoctor: (index) => notifications.doctor = index,
      ),
    );
    if (!mounted) return;
    if (!confirmed) {
      busy = false;
      return;
    }
    scroll.jumpTo(0);
    timer = Timer(callDelay, () async {
      final completed = await push(
        IncomingCallPage(createAudio: widget.createAudio),
      );
      if (!mounted) return;
      if (completed) {
        notifyAfterDelay(Notice.consultation);
      } else {
        busy = false;
      }
    });
  }

  /// 통화 종료 또는 처방전 전송 확인 후 홈으로 돌아오면 5초 뒤 알림을 표시한다.
  /// 기기 알림 예약 결과와 독립적으로 카드 타이머를 실행한다.
  void notifyAfterDelay(Notice notice) {
    timer?.cancel();
    scroll.jumpTo(0);
    scheduled = notice;
    unawaited(
      notifications
          .schedule(notice, noticeDelay)
          .catchError((Object error) => debugPrint('기기 알림 예약 실패 $error')),
    );
    timer = Timer(noticeDelay, () {
      scheduled = null;
      setState(() {
        busy = false;
        pending = notice;
      });
      if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        unawaited(
          notifications
              .deliverIfPending(notice)
              .catchError((Object e) => debugPrint('지연 알림 표시 실패 $e')),
        );
      }
    });
  }

  /// OS 알림, 홈 카드, 종 버튼 모두 여기서 대기 중인 이벤트를 한 번만 소비한다.
  Future<void> openNotice(Notice n) async {
    if (!mounted) return;
    // 복귀 직후 OS 알림 탭이 정지됐던 카드 타이머보다 먼저 올 수 있다.
    if (scheduled == n) {
      timer?.cancel();
      scheduled = null;
      pending = n;
      busy = false;
    }
    if (busy || pending != n) return;
    busy = true;
    setState(() => pending = null);
    dismissToast();
    unawaited(notifications.clear(n));
    if (n == Notice.pharmacy) {
      await push(const FinalPage());
      if (!mounted) return;
      // 입력값과 선택값은 이전 경로에서 폐기된다. 홈 스크롤과 대기 상태도 초기화한다.
      timer?.cancel();
      timer = null;
      scroll.jumpTo(0);
      setState(() {
        pending = null;
        busy = false;
      });
      return;
    }
    final sent = await push(PrescriptionPage(doctor: notifications.doctor));
    if (!mounted) return;
    if (sent) {
      notifyAfterDelay(Notice.pharmacy);
    } else {
      setState(() {
        pending = n;
        busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Palette.background,
    body: SafeArea(
      bottom: false,
      // 상태바는 운영체제에 맡기고 Figma의 y=56에서 상태바 44만 뺀다.
      child: Stack(
        children: [
          ListView(
            controller: scroll,
            padding: EdgeInsets.zero,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 5, 18, 21),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () => showToast(context),
                      child: const Photo(
                        'logo',
                        152,
                        24,
                        key: ValueKey('homeLogo'),
                      ),
                    ),
                    Semantics(
                      button: true,
                      label: '알림',
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          if (pending == null) {
                            showToast(context);
                          } else {
                            openNotice(pending!);
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: const DesignIcon('bell', size: 26),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: Column(
                  spacing: 16,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ConsultationBanner(onTap: start),
                    DepartmentGrid(onSelect: start),
                    GestureDetector(
                      onTap: () => showToast(context),
                      child: const SupplementBanner(),
                    ),
                  ],
                ),
              ),
              const HospitalSection(),
            ],
          ),
          if (pending case final notice?)
            Positioned(
              top: 12,
              left: 20,
              right: 20,
              child: NoticeBanner(
                notice: notice,
                onTap: () => openNotice(notice),
              ),
            ),
        ],
      ),
    ),
    bottomNavigationBar: HomeNavigation(
      onHome: () => scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 230),
        curve: Curves.easeOut,
      ),
    ),
  );
}

class HomeNavigation extends StatelessWidget {
  const HomeNavigation({super.key, required this.onHome});
  final VoidCallback onHome;
  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(top: BorderSide(color: Color(0xfff1f1f1), width: 2)),
    ),
    child: SafeArea(
      top: false,
      // 기본 높이는 56이다. 큰 글자에서는 아이콘과 메뉴명에 필요한 만큼 늘린다.
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Row(
          children: [
            for (final entry in const [
              ('home', '홈'),
              ('history', '진료 내역'),
              ('profile', '마이페이지'),
            ])
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: entry.$1 == "home" ? onHome : () => showToast(context),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 4,
                      children: [
                        DesignIcon(entry.$1),
                        Text(
                          entry.$2,
                          textAlign: TextAlign.center,
                          style: entry.$1 == 'home'
                              ? type(11)
                              : type(
                                  11,
                                  FontWeight.w500,
                                  const Color(0xff999999),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
