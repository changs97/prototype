import 'package:flutter/material.dart';

import '../../theme/design.dart';
import '../../widgets/flow.dart';

/// 처방전 전송은 시뮬레이션이며 외부로 정보를 보내지 않는다.
class PharmacyPage extends StatefulWidget {
  const PharmacyPage({super.key});
  @override
  State<PharmacyPage> createState() => _PharmacyPageState();
}

class _PharmacyPageState extends State<PharmacyPage> {
  bool? direct;
  bool sent = false;
  Future<void> next() async {
    if (direct == true) {
      final result = await Navigator.push<int>(
        context,
        MaterialPageRoute(
          builder: (_) => const ProviderListPage(pharmacy: true),
        ),
      );
      if (!mounted || result == null) return;
    }
    setState(() => sent = true);
  }

  @override
  Widget build(BuildContext context) => sent
      ? FlowPage(
          next: () => Navigator.pop(context, true),
          label: '확인',
          body: const CompletionView(
            '처방전을 전송했어요.',
            'sent',
            '약국에서 조제를 완료하면\n알림을 보내드릴게요!',
          ),
        )
      : FlowPage(
          title: '약국 선택',
          progress: 94 / 375,
          next: direct == null ? null : next,
          body: Column(
            spacing: 20,
            children: [
              Text(
                '약국을 선택해 주세요',
                style: type(20, FontWeight.bold, Colors.black),
              ),
              const SizedBox(height: 0),
              ChoiceTile(
                (name: '가까운 추천 약국에서 받을게요', icon: 'nearby'),
                direct == false,
                () => setState(() => direct = false),
              ),
              ChoiceTile(
                (name: '직접 선택할게요', icon: 'pick'),
                direct == true,
                () => setState(() => direct = true),
              ),
            ],
          ),
        );
}
