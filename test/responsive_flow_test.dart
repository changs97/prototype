import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prototype/pages/home/home_page.dart';
import 'package:prototype/pages/home/widgets/notice_banner.dart';
import 'package:prototype/services/notifications.dart';
import 'package:prototype/widgets/flow.dart';
import 'scenario_test.dart' show FakeAudio;
import 'widget_test.dart' show TestNotifications;

void main() {
  setUpAll(() async {
    final loader = FontLoader('Pretendard');
    for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      loader.addFont(rootBundle.load('assets/fonts/Pretendard-$w.otf'));
    }
    await loader.load();
  });
  for (final (width, height, scale, top, bottom, side)
      in <(double, double, double, double, double, double)>[
        (320, 480, 1, 24, 48, 0),
        (360, 640, 1, 24, 48, 0),
        (1024, 1366, 1.5, 24, 48, 0),
        (320, 568, 1.3, 24, 16, 0),
        (320, 568, 2, 24, 16, 0),
        (360, 800, 1, 32, 24, 0),
        (360, 740, 1, 24, 48, 0),
        (375, 734, 1, 0, 0, 0),
        (360, 880, 1.15, 28, 24, 0),
        (375, 812, 1, 44, 34, 0),
        (390, 844, 1, 47, 34, 0),
        (412, 915, 1.5, 36, 24, 0),
        (430, 932, 2, 59, 34, 0),
        (812, 375, 1, 0, 21, 44),
        (640, 320, 1.15, 24, 16, 0),
        (768, 1024, 1, 24, 20, 0),
      ]) {
    testWidgets('전체 흐름 $width×$height 글자 $scale', (t) async {
      t.view.physicalSize = Size(width, height);
      t.view.devicePixelRatio = 1;
      final safe = FakeViewPadding(
        top: top,
        bottom: bottom,
        left: side,
        right: side,
      );
      t.view.viewPadding = safe;
      t.view.padding = safe;
      addTearDown(t.view.reset);
      final audio = FakeAudio();
      await t.pumpWidget(
        MaterialApp(
          theme: ThemeData(fontFamily: 'Pretendard'),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: HomePage(
            notifications: TestNotifications(),
            createAudio: () => audio,
          ),
        ),
      );
      Future<void> tap(String text) async {
        final target = find.text(text).last;
        await t.ensureVisible(target);
        await t.pumpAndSettle();
        expect(target.hitTestable(), findsOneWidget, reason: text);
        final c = t.getCenter(target);
        expect(c.dy, inInclusiveRange(top, height - bottom));
        expect(c.dx, inInclusiveRange(side, width - side));
        await t.tap(target);
        if (text == '이민호 의사' || text == '바름약국' || text == '선택') {
          final closing = text == '선택';
          final footer = find.byKey(const ValueKey('location-action'));
          await t.pump();
          double opacity() => t.widget<FadeTransition>(footer).opacity.value;
          expect(opacity(), closing ? 1 : 0);
          final gap =
              t.getRect(find.byType(LocationSheet)).bottom -
              t.getRect(footer).bottom;
          for (final ms in closing ? [44, 66] : [150, 90]) {
            await t.pump(Duration(milliseconds: ms));
            expect(
              t.getRect(find.byType(LocationSheet)).bottom -
                  t.getRect(footer).bottom,
              closeTo(gap, .01),
            );
            expect(
              opacity(),
              ms == 150 || ms == 66 ? equals(0) : inExclusiveRange(0, 1),
            );
          }
        }
        await t.pumpAndSettle();
      }

      // 터치 전 위치를 검사해야 ensureVisible로 가려진 버튼이 우연히 통과하지 않는다.
      Future<void> checkSheet() async {
        final button = find.descendant(
          of: find.byType(LocationSheet),
          matching: find.byType(FilledButton),
        );
        expect(button.hitTestable(), findsOneWidget);
        final rect = t.getRect(button);
        expect(height - bottom - rect.bottom, closeTo(20, 0.01));
        expect(rect.height, greaterThanOrEqualTo(48));
        expect(rect.left, greaterThanOrEqualTo(side + 20));
        expect(rect.right, lessThanOrEqualTo(width - side - 20));
        if (width > height) {
          await t.drag(find.byType(LocationSheet), const Offset(0, -90));
          await t.pumpAndSettle();
          expect(t.getRect(button), rect);
        }
      }

      Future<void> wait(int seconds) async {
        await t.pump(Duration(seconds: seconds));
        await t.pumpAndSettle();
      }

      await tap('바로 진료 신청하기');
      await tap('정신건강의학과');
      await tap('다음');
      t.view.padding = FakeViewPadding(top: top, left: side, right: side);
      t.view.viewInsets = FakeViewPadding(
        bottom: height < 400 ? height * .56 : height * .39,
      );
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), '기침 증상이 있습니다. ' * 15);
      await t.pumpAndSettle();
      await tap('다음');
      t.view.viewInsets = const FakeViewPadding();
      t.view.padding = safe;
      await t.pumpAndSettle();
      await tap('직접 선택할게요');
      await tap('다음');
      await tap('지역');
      await tap('동작구');
      await t.tap(find.widgetWithText(FilledButton, '선택'));
      await t.pumpAndSettle();
      expect(find.text('닥터킴이비인후과'), findsNothing);
      await tap('이민호 의사');
      expect(find.byType(LocationSheet), findsOneWidget);
      await checkSheet();
      await tap('선택');
      await tap('신청 하기');
      await tap('확인');
      await wait(3);
      await tap('응답');
      audio.end.add(null);
      await t.pumpAndSettle();
      await wait(5);
      expect(find.byType(NoticeBanner), findsOneWidget);
      await tap(Notice.consultation.message);
      await tap('약국 선택하기');
      await tap('직접 선택할게요');
      await tap('다음');
      await tap('바름약국');
      await checkSheet();
      await tap('선택');
      await tap('확인');
      await wait(5);
      await tap(Notice.pharmacy.message);
      await tap('다시 시작');
      expect(find.text('바로 진료 신청하기'), findsOneWidget);
    });
  }
}
