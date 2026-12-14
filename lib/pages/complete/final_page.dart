import 'package:flutter/material.dart';

import '../../widgets/flow.dart';

/// 완료 시안에 반복 테스트용 하단 버튼을 추가했다.
/// 기존 홈으로 pop해야 새 홈이 쌓이거나 알림 콜백이 중복되지 않는다.
class FinalPage extends StatelessWidget {
  const FinalPage({super.key});
  @override
  Widget build(BuildContext context) => FlowPage(
    label: '다시 시작',
    next: () => Navigator.pop(context, true),
    body: const CompletionView(
      '테스트를 완료했어요!',
      'done',
      '모든 테스트를 완료했어요\n참여해주셔서 감사합니다.',
    ),
  );
}
