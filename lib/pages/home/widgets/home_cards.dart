import 'package:flutter/material.dart';

import '../../../models/clinic.dart';
import '../../../theme/design.dart';
import '../../../widgets/assets.dart';
import '../../../widgets/centered_label.dart';
import '../../../widgets/toast.dart';

/// 홈 상단의 신청 카드. 그림은 카드 하단에 맞춘다.
class ConsultationBanner extends StatelessWidget {
  const ConsultationBanner({super.key, required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Container(
    height: 138,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Stack(
      children: [
        // 기준 카드 폭 335. 작은 기기에서만 그림을 줄여 문구와 겹치지 않게 한다.
        Positioned.fill(
          child: LayoutBuilder(
            builder: (context, bounds) {
              final scale = (bounds.maxWidth / 335).clamp(0.0, 1.0);
              return Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: EdgeInsets.only(top: 16, right: 24 * scale),
                  child: Photo('doctor', 105 * scale, 111 * scale),
                ),
              );
            },
          ),
        ),
        Positioned(
          left: 16,
          top: 16,
          right: 124,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 26,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text('진료가 필요하신가요?', style: type(18, FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 4),
              SizedBox(
                height: 24,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '간편하게 진료를 신청하세요',
                    style: type(16, FontWeight.w400, Palette.muted),
                  ),
                ),
              ),
            ],
          ),
        ),
        // 텍스트 행간에 무관하게 카드 좌측·하단 여백을 각각 16으로 유지한다.
        Positioned(
          left: 16,
          bottom: 16,
          child: ConsultationButton(onTap: onTap),
        ),
      ],
    ),
  );
}

class ConsultationButton extends StatelessWidget {
  const ConsultationButton({super.key, required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 139,
        height: 40,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Palette.primary,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: CenteredLabel(
              '바로 진료 신청하기',
              type(16, FontWeight.w600, Colors.white).copyWith(height: 1.5),
            ),
          ),
        ),
      ),
    ),
  );
}

class DepartmentGrid extends StatelessWidget {
  const DepartmentGrid({super.key, required this.onSelect});
  final ValueChanged<String> onSelect;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('과목별 진료보기', style: type(16)),
        for (int row = 0; row < 2; row++) ...[
          const SizedBox(height: 17),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final item in categories.skip(row * 4).take(4))
                Flexible(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onSelect(item.name),
                    child: SizedBox(
                      width: 63,
                      child: Column(
                        children: [
                          DesignIcon(item.icon, size: 40),
                          SizedBox(
                            height: 20,
                            child: CenteredLabel(
                              item.name,
                              type(
                                14,
                                FontWeight.w600,
                                const Color(0xff505050),
                              ).copyWith(height: 20 / 14),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    ),
  );
}

class SupplementBanner extends StatelessWidget {
  const SupplementBanner({super.key});
  @override
  Widget build(BuildContext context) => Container(
    height: 86,
    padding: const EdgeInsets.only(left: 20, right: 16),
    decoration: BoxDecoration(
      color: const Color(0xff3d8cfa),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        Expanded(
          child: FittedBox(
            alignment: Alignment.centerLeft,
            fit: BoxFit.scaleDown,
            child: Text(
              '내 몸에 필요한 영양제,\n제대로 알고 챙기세요',
              style: type(18, FontWeight.w600, Colors.white),
            ),
          ),
        ),
        Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Container(
              width: 58,
              height: 14,
              decoration: const ShapeDecoration(
                color: Color(0xff2b6cc6),
                shape: StadiumBorder(),
              ),
            ),
            const Photo('supplements', 68, 68),
          ],
        ),
      ],
    ),
  );
}

class HospitalSection extends StatelessWidget {
  const HospitalSection({super.key});
  static const selected = 0;
  @override
  Widget build(BuildContext context) => Container(
    color: Colors.white,
    padding: const EdgeInsets.only(top: 24, bottom: 28),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text('지금 바로 예약 가능한 병원', style: type(18, FontWeight.bold)),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            spacing: 8,
            children: [
              for (int i = 0; i < HospitalTab.widths.length; i++)
                HospitalTab(index: i, selected: selected == i),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            spacing: 13,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int i = 0; i < hospitals.length; i++)
                Expanded(
                  child: GestureDetector(
                    onTap: () => showToast(context),
                    child: HospitalCard(i),
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Figma의 탭 너비는 테두리를 포함한 값이다. DecoratedBox로 선을 그려
/// 비선택 탭에서도 1px 테두리가 텍스트의 내부 여백에 더해지지 않게 한다.
class HospitalTab extends StatelessWidget {
  const HospitalTab({super.key, required this.index, required this.selected});
  static const widths = <double>[80, 61, 48, 61, 48, 75, 61];
  final int index;
  final bool selected;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: GestureDetector(
      onTap: () => showToast(context),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: widths[index],
        height: 32,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: selected ? Palette.ink : Colors.white,
            border: selected
                ? null
                : Border.all(color: const Color(0xfff1f1f1)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: CenteredLabel(
              index == 2 ? '내과' : categories[index].name,
              type(
                16,
                selected ? FontWeight.w600 : FontWeight.w500,
                selected ? Colors.white : Palette.muted,
              ).copyWith(height: 1.5),
            ),
          ),
        ),
      ),
    ),
  );
}

class HospitalCard extends StatelessWidget {
  const HospitalCard(this.index, {super.key});
  final int index;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AspectRatio(
        aspectRatio: 103 / 80,
        child: Photo(
          'hospital${index + 1}',
          double.infinity,
          double.infinity,
          radius: 8,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        hospitals[index].$1,
        style: type(14),
        // 작은 화면과 큰 글자에서는 병원명 전체를 다음 줄까지 표시한다.
      ),
      Text(
        hospitals[index].$2,
        style: type(16, FontWeight.w400, Palette.muted),
      ),
    ],
  );
}
