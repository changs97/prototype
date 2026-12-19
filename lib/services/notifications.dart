import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'package:timezone/timezone.dart' as tz;
import '../models/clinic.dart';

/// 앱 카드와 기기 알림에서 같은 문구를 사용한다. 줄바꿈은 Figma 기준이다.
enum Notice {
  consultation('진료 잘 받으셨나요?\n처방전을 확인해 주세요', 'notice_consultation'),
  pharmacy('약 조제가 완료되었어요!\n약국으로 방문해주세요.', 'notice_pharmacy');

  const Notice(this.message, this.icon);
  final String message, icon;
}

/// 실제 OS 알림을 사용한다. 앱 종료 후 알림을 탭한 경우도 구분한다.
class ClinicNotifications {
  final plugin = FlutterLocalNotificationsPlugin();
  bool ready = false;
  int doctor = recommendedDoctor;
  // 같은 알림 ID를 재사용하더라도 이전 테스트에서 늦게 도착한 탭은 무시한다.
  String? _activePayload;

  Future<void> clear(Notice notice) async {
    _activePayload = null;
    if (!ready) return;
    try {
      await plugin.cancel(notice.index);
    } catch (e) {
      debugPrint('기기 알림 정리 실패 $e');
    }
  }

  Future<Notice?> initialize(ValueChanged<Notice> onTap) async {
    if (kIsWeb ||
        ![
          TargetPlatform.android,
          TargetPlatform.iOS,
        ].contains(defaultTargetPlatform)) {
      return null;
    }
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('ic_clinic_notice'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestSoundPermission: false,
        requestBadgePermission: false,
      ),
    );
    final initialized =
        await plugin.initialize(
          settings,
          onDidReceiveNotificationResponse: (r) {
            if (r.payload != _activePayload) return;
            final notice = parse(r.payload);
            if (notice != null) onTap(notice);
          },
        ) ??
        false;
    // iOS에서는 initialize가 권한 허용 여부를 반환한다. 권한을 나중에
    // 요청하도록 설정하면 정상 초기화 후에도 false가 반환된다.
    ready = defaultTargetPlatform == TargetPlatform.iOS || initialized;
    final launch = await plugin.getNotificationAppLaunchDetails();
    // 앱이 종료된 뒤에도 알림에 담은 목록 번호로 담당의사를 복원한다.
    final parts = launch?.notificationResponse?.payload?.split(':');
    if (parts != null && parts.length == 3) {
      final id = int.tryParse(parts.last);
      if (id != null && id >= 0 && id < doctors.length) doctor = id;
    }
    return launch?.didNotificationLaunchApp == true
        ? parse(launch?.notificationResponse?.payload)
        : null;
  }

  Notice? parse(String? payload) => Notice.values
      .where((n) => n.name == payload?.split(':').first)
      .firstOrNull;
  Future<void> requestPermission() async {
    if (!ready) return;
    await plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    await plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, sound: true, badge: true);
  }

  // Android가 부정확한 예약을 지연하면 앱이 실행 중인 경우에만 직접 표시한다.
  // 이미 OS가 전달했거나 사용자가 카드를 누른 알림은 중복 표시하지 않는다.
  static const details = NotificationDetails(
    android: AndroidNotificationDetails(
      'clinic_updates',
      '진료 및 조제 알림',
      importance: Importance.max,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(
      presentAlert: true,
      presentBanner: true,
      presentList: true,
      presentSound: true,
    ),
  );
  String? _delayed;
  Future<void> deliverIfPending(Notice n) async {
    final token = _delayed;
    if (token == null || token != _activePayload || parse(token) != n) return;
    final pending = await plugin.pendingNotificationRequests();
    if (token != _activePayload || !pending.any((r) => r.payload == token)) {
      return;
    }
    await plugin.cancel(n.index);
    if (token != _activePayload) return;
    await plugin.show(
      n.index,
      '우리진료',
      n.message.replaceAll('\n', ' '),
      details,
      payload: token,
    );
  }

  // OS에 먼저 등록해야 Flutter가 백그라운드에서 멈춰도 알림을 전달할 수 있다.
  Future<void> schedule(Notice n, Duration delay) async {
    if (!ready) return;
    final payload =
        '${n.name}:${DateTime.now().microsecondsSinceEpoch}:$doctor';
    _activePayload = payload;
    final android = plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final exact = await android?.canScheduleExactNotifications() ?? false;
    if (_activePayload != payload) return;
    _delayed = android != null && !exact ? payload : null;
    await plugin.zonedSchedule(
      n.index,
      '우리진료',
      n.message.replaceAll('\n', ' '),
      tz.TZDateTime.now(tz.UTC).add(delay),
      details,
      androidScheduleMode: exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      payload: payload,
    );
  }
}
