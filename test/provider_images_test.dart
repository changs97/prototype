import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prototype/widgets/assets.dart';
import 'package:prototype/widgets/flow.dart';

// 모델 순서가 달라져도 잘못 연결된 사진을 찾을 수 있도록 시안의 이름을 기준으로 검사한다.
const clinics = {
  '닥터킴이비인후과': 'doc1',
  '서여의도의원': 'doc2',
  '민이비인후과의원': 'doc3',
  '퀴앤코플러스이비인후과의원': 'doc4',
  '오상연내과의원': 'doc5',
  '세명내과의원': 'doc6',
  '중앙내과의원': 'doc7',
  '중앙대학교병원': 'doc8',
};
const shops = {
  '바름약국': 'ph1',
  '씨에이정문약국,공공심야약국': 'ph2',
  '명수대약국': 'ph3',
  '정다운메디칼우리약국': 'ph4',
  '천사약국': 'ph5',
};

void main() {
  for (final group in ['병원', '동작구', '약국']) {
    testWidgets('$group 전체 목록과 상세 사진 확인', (t) async {
      t.view.devicePixelRatio = 3;
      t.view.physicalSize = const Size(1125, 2436);
      addTearDown(t.view.reset);
      await t.pumpWidget(
        MaterialApp(home: ProviderListPage(pharmacy: group == '약국')),
      );
      await t.pumpAndSettle();
      if (group == '동작구') {
        for (final label in ['지역', '동작구', '선택']) {
          await t.tap(find.text(label));
          await t.pumpAndSettle();
        }
      }
      final entries = group == '약국'
          ? shops.entries
          : clinics.entries.skip(group == '동작구' ? 3 : 0);
      for (final e in entries) {
        final label = find.text(e.key);
        await t.scrollUntilVisible(
          label,
          100,
          scrollable: find.byType(Scrollable).first,
        );
        await t.pumpAndSettle();
        final row = find.ancestor(of: label, matching: find.byType(Row)).first;
        final thumb = find.descendant(of: row, matching: find.byType(Photo));
        expect(t.widget<Photo>(thumb).name, e.value);
        expect(t.getSize(thumb), const Size.square(88));
        await t.tap(label);
        await t.pumpAndSettle();
        final photo = find.descendant(
          of: find.byType(LocationSheet),
          matching: find.byType(Photo),
        );
        final expected =
            const {'doc4': 'doc4_detail', 'ph1': 'ph1_detail'}[e.value] ??
            e.value;
        expect(t.widget<Photo>(photo).name, expected);
        expect(t.getSize(photo), const Size.square(335));
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
      }
    });
  }
}
