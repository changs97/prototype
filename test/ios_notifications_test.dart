import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prototype/services/notifications.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('iOS 초기 권한 요청 생략 후에도 권한과 두 알림을 전달한다', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    IOSFlutterLocalNotificationsPlugin.registerWith();
    const channel = MethodChannel('dexterous.com/flutter/local_notifications');
    final calls = <MethodCall>[];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    addTearDown(() {
      messenger.setMockMethodCallHandler(channel, null);
      debugDefaultTargetPlatformOverride = null;
    });
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      if (call.method == 'initialize') return false;
      if (call.method == 'requestPermissions') return true;
      return null;
    });
    final service = ClinicNotifications();
    await service.initialize((_) {});
    await service.requestPermission();
    for (final notice in Notice.values) {
      await service.schedule(notice, const Duration(seconds: 5));
    }
    expect(
      calls
          .singleWhere((c) => c.method == 'requestPermissions')
          .arguments['alert'],
      true,
    );
    final shown = calls.where((c) => c.method == 'zonedSchedule');
    expect(shown, hasLength(2));
    for (final call in shown) {
      final details = call.arguments['platformSpecifics'];
      expect(details['presentBanner'], true);
      expect(details['presentList'], true);
      expect(details['presentSound'], true);
    }
  });
}
