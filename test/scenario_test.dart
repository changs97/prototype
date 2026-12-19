import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prototype/models/clinic.dart';
import 'package:prototype/pages/consultation/consultation_page.dart';
import 'package:prototype/pages/home/home_page.dart';
import 'package:prototype/pages/home/widgets/notice_banner.dart';
import 'package:prototype/services/consultation_audio.dart';
import 'package:prototype/services/notifications.dart';
import 'package:prototype/widgets/assets.dart';
import 'package:prototype/widgets/flow.dart';
import 'widget_test.dart' show TestNotifications;

/// 네이티브 출력 장치만 대체한다. 실제 응답 탭과 완료 이벤트 경로를 그대로 검사한다.
class FakeAudio implements ConsultationAudio {
  final end = StreamController<void>();
  int plays = 0;
  @override
  Stream<void> get completed => end.stream;
  @override
  Future<void> play() async {
    plays++;
  }

  @override
  Future<void> dispose() => end.close();
}

Future<void> press(WidgetTester t, String text) async {
  await t.tap(find.text(text).last);
  await t.pumpAndSettle();
}

void screen(
  WidgetTester t,
  double width,
  double height, {
  double top = 0,
  double bottom = 0,
}) {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = Size(width, height);
  t.view.padding = FakeViewPadding(top: top, bottom: bottom);
  t.view.viewPadding = FakeViewPadding(top: top, bottom: bottom);
  addTearDown(t.view.reset);
}

void main() {
  testWidgets('지역을 고르기 전에는 비활성, 동작구만 선택 가능', (t) async {
    screen(t, 375, 812);
    await t.pumpWidget(
      const MaterialApp(home: ProviderListPage(pharmacy: false)),
    );
    await press(t, '지역');
    expect(t.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
    await press(t, '강남구');
    expect(t.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
    await t.pump(const Duration(seconds: 2));
    await press(t, '동작구');
    await press(t, '선택');
    expect(find.text('동작구'), findsOneWidget);
    expect(find.text('닥터킴이비인후과'), findsNothing);
    expect(find.text('중앙내과의원'), findsOneWidget);
    expect(find.text('중앙대학교병원'), findsOneWidget);
  });

  testWidgets('두 번 연속 진행하고 이전 알림과 동시 탭을 무시한다', (t) async {
    screen(t, 375, 812, top: 44, bottom: 34);
    final notices = TestNotifications();
    final players = <FakeAudio>[];
    await t.pumpWidget(
      MaterialApp(
        home: HomePage(
          notifications: notices,
          createAudio: () {
            final a = FakeAudio();
            players.add(a);
            return a;
          },
        ),
      ),
    );
    for (int round = 0; round < 2; round++) {
      expect(find.byType(NoticeBanner), findsNothing);
      notices.tap(Notice.pharmacy);
      await t.pumpAndSettle();
      expect(t.getTopLeft(find.byKey(const ValueKey('homeLogo'))).dy, 60);
      await press(t, '바로 진료 신청하기');
      expect(
        t.widget<ChoiceTile>(find.byType(ChoiceTile).first).selected,
        isFalse,
      );
      expect(t.widget<TextButton>(find.byType(TextButton)).onPressed, isNull);
      await press(t, round == 0 ? '피부과' : '내과');
      await press(t, '다음');
      expect(
        t.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
      await t.enterText(find.byType(TextField), '증상 $round');
      await press(t, '다음');
      expect(t.widget<TextButton>(find.byType(TextButton)).onPressed, isNull);
      await press(t, '추천 의사에게 받을게요');
      await press(t, '다음');
      expect(find.text(round == 0 ? '피부과' : '내과'), findsOneWidget);
      await press(t, '신청 하기');
      await press(t, '확인');
      await t.pump(const Duration(seconds: 2));
      expect(find.text('응답'), findsNothing);
      await t.pump(const Duration(seconds: 1));
      await t.pumpAndSettle();
      await t.tap(find.text('응답'));
      await t.tap(find.text('응답'));
      await t.pumpAndSettle();
      expect(players.length, round + 1);
      expect(players.last.plays, 1);
      await t.pump(const Duration(seconds: 6));
      expect(find.byType(NoticeBanner), findsNothing);
      players.last.end.add(null);
      await t.pumpAndSettle();
      for (final n in Notice.values) {
        await t.pump(const Duration(seconds: 4));
        expect(find.byType(NoticeBanner), findsNothing);
        await t.pump(const Duration(seconds: 1));
        await t.pumpAndSettle();
        expect(notices.shown.last, n);
        final card = find.byType(NoticeBanner);
        expect(t.getRect(card), const Rect.fromLTWH(20, 56, 335, 88));
        expect(find.text(n.message), findsOneWidget);
        if (round == 0) {
          await t.tap(card);
          notices.tap(n);
        } else {
          notices.tap(n);
          notices.tap(n);
        }
        await t.pumpAndSettle();
        if (n == Notice.consultation) {
          expect(find.text('중앙내과의원'), findsOneWidget);
          expect(find.text('민소희'), findsOneWidget);
          await press(t, '약국 선택하기');
          expect(
            t.widget<TextButton>(find.byType(TextButton)).onPressed,
            isNull,
          );
          await press(t, '가까운 추천 약국에서 받을게요');
          await press(t, '다음');
          await press(t, '확인');
        } else {
          await press(t, '다시 시작');
        }
      }
    }
    expect(notices.shown, [...Notice.values, ...Notice.values]);
  });

  for (final (category, name, icon) in [
    ('감기/독감', '내과', 'internal'),
    ('방광염', '비뇨기과', 'urology'),
    ('안과', '안과', 'eye'),
    ('소화불량', '내과', 'internal'),
    ('소아과', '소아과', 'child_consult'),
    ('피부과', '피부과', 'skin'),
    ('이빈후과', '이빈후과', 'ent'),
  ]) {
    testWidgets('홈 $category → 증상 입력 → $name 확인', (t) async {
      screen(t, 360, 780, top: 32, bottom: 24);
      await t.pumpWidget(
        MaterialApp(home: HomePage(notifications: TestNotifications())),
      );
      await t.tap(find.text(category).first);
      await t.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);
      expect(find.byType(ChoiceTile), findsNothing);
      await t.enterText(find.byType(TextField), '테스트 증상');
      await press(t, '다음');
      expect(t.widget<TextButton>(find.byType(TextButton)).onPressed, isNull);
      await press(t, '추천 의사에게 받을게요');
      await press(t, '다음');
      final row = find.byType(SummaryRow).first;
      expect(
        find.descendant(of: row, matching: find.text(name)),
        findsOneWidget,
      );
      final image = find.descendant(of: row, matching: find.byType(DesignIcon));
      expect(t.widget<DesignIcon>(image).name, icon);
      expect(t.getSize(image), const Size.square(20));
      for (int i = 0; i < 3; i++) {
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
      }
      expect(find.text('과목별 진료보기'), findsOneWidget);
    });
  }
  for (final item in departments) {
    testWidgets('${item.name} 신청과 확인 화면의 아이콘 일치', (t) async {
      screen(t, 360, 780, top: 32, bottom: 24);
      await t.pumpWidget(const MaterialApp(home: ConsultationPage()));
      await press(t, item.name);
      for (int i = 0; i < 3; i++) {
        if (i == 2) await press(t, '추천 의사에게 받을게요');
        await press(t, '다음');
      }
      final row = find.byType(SummaryRow).first;
      expect(
        find.descendant(of: row, matching: find.text(item.name)),
        findsOneWidget,
      );
      final icon = find.descendant(of: row, matching: find.byType(DesignIcon));
      expect(t.widget<DesignIcon>(icon).name, item.icon);
      expect(t.getSize(icon), const Size.square(20));
      expect(
        t.getBottomLeft(find.byType(TextButton)).dy,
        lessThanOrEqualTo(756),
      );
    });
  }
  testWidgets('작은 화면의 키보드와 하단 제스처 영역을 각각 한 번만 반영한다', (t) async {
    screen(t, 320, 640, top: 24, bottom: 16);
    await t.pumpWidget(const MaterialApp(home: ConsultationPage()));
    await press(t, '내과');
    await press(t, '다음');
    t.view.padding = const FakeViewPadding(top: 24);
    t.view.viewInsets = const FakeViewPadding(bottom: 268);
    await t.pumpAndSettle();
    expect(t.getBottomLeft(find.byType(TextButton)).dy, 372);
    await t.enterText(find.byType(TextField), '기침이 나요');
    await press(t, '다음');
    t.view.viewInsets = const FakeViewPadding();
    t.view.padding = const FakeViewPadding(top: 24, bottom: 16);
    await t.pumpAndSettle();
    expect(t.getBottomLeft(find.byType(TextButton)).dy, 624);
  });
  testWidgets('기기 알림을 사용할 수 없어도 홈 카드로 이동하고 뒤로 가면 다시 보인다', (t) async {
    screen(t, 360, 800, top: 30, bottom: 20);
    final n = TestNotifications();
    final audio = FakeAudio();
    await t.pumpWidget(
      MaterialApp(
        home: HomePage(notifications: n, createAudio: () => audio),
      ),
    );
    for (final name in [
      '바로 진료 신청하기',
      '내과',
      '다음',
      '다음',
      '추천 의사에게 받을게요',
      '다음',
      '신청 하기',
      '확인',
    ]) {
      await press(t, name);
    }
    await t.pump(const Duration(seconds: 3));
    await t.pumpAndSettle();
    await press(t, '응답');
    audio.end.add(null);
    await t.pumpAndSettle();
    await t.pump(const Duration(seconds: 5));
    await t.pumpAndSettle();
    expect(n.ready, isFalse);
    await press(t, Notice.consultation.message);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byType(NoticeBanner), findsOneWidget);
    await press(t, Notice.consultation.message);
    await press(t, '약국 선택하기');
    expect(find.text('약국 선택'), findsOneWidget);
  });
}
