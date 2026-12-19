import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prototype/pages/home/home_page.dart';
import 'package:prototype/pages/home/widgets/home_cards.dart';
import 'widget_test.dart' show TestNotifications;

void main() {
  setUpAll(() async {
    final loader = FontLoader('Pretendard');
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      loader.addFont(rootBundle.load('assets/fonts/Pretendard-$weight.otf'));
    }
    await loader.load();
  });
  for (final (width, scale) in [
    (375.0, 1.0),
    (360.0, 1.15),
    (320.0, 1.3),
    (412.0, 1.5),
  ]) {
    testWidgets('홈 너비 $width 글자 배율 $scale – 버튼과 모든 병원 탭의 실제 글자 중심 및 여백', (
      t,
    ) async {
      t.view.physicalSize = Size(width * 3, 874 * 3);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        MaterialApp(
          theme: ThemeData(fontFamily: 'Pretendard'),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: HomePage(notifications: TestNotifications()),
        ),
      );
      await t.pumpAndSettle();
      // FittedBox의 축소가 적용된 화면 좌표를 사용한다. 레이아웃 전의 원래 텍스트 폭과 구분한다.
      void check(Finder control, Size size, double dx, double dy) {
        final label = find.descendant(of: control, matching: find.byType(Text));
        final box = t.getRect(control);
        final textBox = t.renderObject<RenderBox>(label);
        final rect = Rect.fromPoints(
          textBox.localToGlobal(Offset.zero),
          textBox.localToGlobal(textBox.size.bottomRight(Offset.zero)),
        );
        expect(box.size, size);
        expect(rect.center.dx, closeTo(box.center.dx, .01));
        expect(rect.center.dy, closeTo(box.center.dy, .01));
        expect(rect.left - box.left, greaterThanOrEqualTo(dx - .01));
        expect(rect.top - box.top, greaterThanOrEqualTo(dy - .01));
        expect(t.widget<Text>(label).maxLines, 1);
        expect(t.widget<Text>(label).textAlign, TextAlign.center);
      }

      final button = find.byType(ConsultationButton);
      check(button, const Size(139, 40), 12, 8);
      final banner = t.getRect(find.byType(ConsultationBanner));
      expect(
        t.getRect(button).bottomLeft,
        banner.bottomLeft + const Offset(16, -16),
      );
      final tabs = find.byType(HospitalTab);
      expect(tabs, findsNWidgets(7));
      for (var i = 0; i < 7; i++) {
        check(
          tabs.at(i),
          Size(const <double>[80, 61, 48, 61, 48, 75, 61][i], 32),
          10,
          4,
        );
        if (i > 0) {
          expect(
            t.getRect(tabs.at(i)).left - t.getRect(tabs.at(i - 1)).right,
            closeTo(8, .01),
          );
        }
      }
      if (width == 375) {
        expect(t.getRect(button).topLeft, const Offset(36, 154));
        expect(t.getRect(tabs.first).topLeft, const Offset(20, 623));
        expect(
          t.getRect(find.byType(HospitalCard).first).topLeft,
          const Offset(20, 679),
        );
      }
    });
  }
}
