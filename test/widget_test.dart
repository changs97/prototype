import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prototype/pages/home/home_page.dart';
import 'package:prototype/services/notifications.dart';
import 'package:prototype/pages/call/incoming_call_page.dart';

class TestNotifications extends ClinicNotifications {
  late ValueChanged<Notice> tap;
  final shown = <Notice>[];
  int permissionRequests = 0;
  @override
  Future<void> requestPermission() async {
    permissionRequests++;
  }

  @override
  Future<Notice?> initialize(ValueChanged<Notice> onTap) async {
    tap = onTap;
    return null;
  }

  @override
  Future<void> schedule(Notice n, Duration delay) async {
    expectSync(delay, const Duration(seconds: 5));
    shown.add(n);
  }
}

void main() {
  testWidgets('홈에서 신청 완료 후 3초 뒤 수신 화면 표시', (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final notifications = TestNotifications();
    await tester.pumpWidget(
      MaterialApp(home: HomePage(notifications: notifications)),
    );
    await tester.pumpAndSettle();
    expect(find.text('진료가 필요하신가요?'), findsOneWidget);
    expect(notifications.permissionRequests, 1);
    for (final label in [
      '바로 진료 신청하기',
      '내과',
      '다음',
      '다음',
      '추천 의사에게 받을게요',
      '다음',
      '신청 하기',
      '확인',
    ]) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    expect(find.byType(IncomingCallPage), findsNothing);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('응답'), findsOneWidget);
    // 네이티브 재생 완료 시 전달되는 결과를 모의한다.
    Navigator.pop(tester.element(find.byType(IncomingCallPage)), true);
    await tester.pumpAndSettle();
    expect(notifications.permissionRequests, 1);
    expect(notifications.shown, [Notice.consultation]);
    await tester.pump(const Duration(seconds: 5));
    expect(notifications.shown, [Notice.consultation]);
    notifications.tap(Notice.consultation);
    await tester.pumpAndSettle();
    for (final label in ['약국 선택하기', '가까운 추천 약국에서 받을게요', '다음', '확인']) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    // 앱 복귀 시 카드 타이머보다 기기 알림 탭이 빠른 경우.
    expect(notifications.shown, [Notice.consultation, Notice.pharmacy]);
    notifications.tap(Notice.pharmacy);
    await tester.pumpAndSettle();
    expect(find.text('테스트를 완료했어요!'), findsOneWidget);
  });
  testWidgets('헤더가 본문과 함께 이동하고 미구현 메뉴는 토스트만 표시한다', (t) async {
    t.view.physicalSize = const Size(375, 734);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(home: HomePage(notifications: TestNotifications())),
    );
    await t.pumpAndSettle();
    final header = find.byKey(const ValueKey('homeLogo'), skipOffstage: false);
    final before = t.getTopLeft(header);
    final tab = t.getTopLeft(find.text('홈'));
    await t.drag(find.byType(ListView), const Offset(0, -180));
    await t.pumpAndSettle();
    expect(t.getTopLeft(header).dy, lessThan(before.dy));
    expect(t.getTopLeft(find.text('홈')), tab);
    await t.tap(find.text('홈'));
    await t.pumpAndSettle();
    expect(t.getTopLeft(header), before);
    for (final label in ['진료 내역', '마이페이지', '전체보기']) {
      await t.tap(find.text(label));
      await t.pumpAndSettle();
      expect(find.text('아직 구현되지 않은 기능입니다.'), findsOneWidget);
      await t.pump(const Duration(seconds: 2));
      await t.pumpAndSettle();
    }
  });
  testWidgets('진료와 약국 직접 선택, 바텀시트 닫기와 선택 확인', (t) async {
    t.view.physicalSize = const Size(375, 734);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final notifications = TestNotifications();
    await t.pumpWidget(
      MaterialApp(home: HomePage(notifications: notifications)),
    );
    Future<void> tap(String label) async {
      await t.tap(find.text(label).last);
      await t.pumpAndSettle();
    }

    await tap('바로 진료 신청하기');
    await tap('피부과');
    await tap('다음');
    await t.enterText(find.byType(TextField), '두드러기가 있습니다.');
    await tap('다음');
    await tap('직접 선택할게요');
    await tap('다음');
    await tap('이민호 의사');
    await t.tapAt(const Offset(20, 100));
    await t.pumpAndSettle();
    await tap('한진수 의사');
    await tap('선택');
    expect(find.text('한진수 의사'), findsOneWidget);
    expect(find.text('두드러기가 있습니다.'), findsOneWidget);
    await tap('신청 하기');
    await tap('확인');
    await t.pump(const Duration(seconds: 3));
    await t.pumpAndSettle();
    await tap('거절');
    expect(find.text('아직 구현되지 않은 기능입니다.'), findsOneWidget);
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();
    Navigator.pop(t.element(find.byType(IncomingCallPage)), true);
    await t.pumpAndSettle();
    await t.pump(const Duration(seconds: 5));
    notifications.tap(Notice.consultation);
    await t.pumpAndSettle();
    expect(find.text('서여의도의원'), findsOneWidget);
    await tap('약국 선택하기');
    await tap('직접 선택할게요');
    await tap('다음');
    await tap('바름약국');
    await tap('선택');
    expect(find.text('처방전을 전송했어요.'), findsOneWidget);
  });
}
