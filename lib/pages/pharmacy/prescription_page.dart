import 'package:flutter/material.dart';

import '../../models/clinic.dart';
import '../../theme/design.dart';
import '../../widgets/flow.dart';
import 'pharmacy_page.dart';

/// 진료 알림의 첫 화면. 약국에서 뒤로 가면 같은 처방전을 다시 보여 준다.
class PrescriptionPage extends StatelessWidget {
  const PrescriptionPage({super.key, required this.doctor});
  final int doctor;
  @override
  Widget build(BuildContext context) => FlowPage(
    title: '처방전 확인',
    label: '약국 선택하기',
    next: () async {
      final sent = await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => const PharmacyPage()),
      );
      if (context.mounted && sent == true) Navigator.pop(context, true);
    },
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '처방전이 발급되었어요',
          style: type(20, FontWeight.bold, Colors.black).copyWith(height: 1.4),
        ),
        const SizedBox(height: 8),
        Text(
          '의사 선생님이 발급한 처방전을 확인해 주세요.',
          style: type(
            16,
            FontWeight.w500,
            const Color(0xff505050),
          ).copyWith(height: 1.5),
        ),
        const SizedBox(height: 24),
        PrescriptionCard(doctor: doctor),
      ],
    ),
  );
}

class PrescriptionCard extends StatelessWidget {
  const PrescriptionCard({super.key, required this.doctor});
  final int doctor;
  @override
  Widget build(BuildContext context) {
    final provider = doctors[doctor];
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xfffafafa),
        border: Border.all(color: const Color(0xffe4e4e4)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        spacing: 24,
        children: [
          Row(
            spacing: 8,
            children: [
              // Figma image 60의 40×40 프레임 내부 크롭.
              SizedBox.square(
                dimension: 40,
                child: Stack(
                  children: [
                    Positioned(
                      left: -10.06,
                      top: -8.632,
                      width: 62.656,
                      height: 57.26,
                      child: Image.asset(
                        'assets/images/prescription.png',
                        fit: BoxFit.fill,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('전자 처방전', style: type(16).copyWith(height: 1.5)),
                    Text(
                      '2026.12.20 발급',
                      style: type(14, FontWeight.w400, const Color(0xff505050)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          _Fields([
            ('환자명', '김OO'),
            ('의료기관', provider.$2),
            ('담당의사', provider.$1.replaceFirst(' 의사', '')),
          ]),
          const _Fields([
            ('약품명', '복용량'),
            ('타이레놀정', '1회 1정'),
            ('레보드로프로피진정', '1회 1정'),
            ('암브록솔정', '1회 1정'),
          ], medication: true),
        ],
      ),
    );
  }
}

class _Fields extends StatelessWidget {
  const _Fields(this.rows, {this.medication = false});
  final List<(String, String)> rows;
  final bool medication;
  @override
  Widget build(BuildContext context) => DefaultTextStyle(
    style: type(
      16,
      medication ? FontWeight.w400 : FontWeight.w500,
      medication ? const Color(0xff505050) : Palette.ink,
    ).copyWith(height: 1.5),
    child: Column(
      spacing: 8,
      children: [
        for (final row in rows)
          Row(
            spacing: 8,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(flex: medication ? 3 : 2, child: Text(row.$1)),
              Flexible(
                flex: medication ? 2 : 5,
                child: Text(row.$2, textAlign: TextAlign.right),
              ),
            ],
          ),
      ],
    ),
  );
}
