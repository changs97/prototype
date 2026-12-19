import 'package:flutter/material.dart';
import '../theme/design.dart';
import 'assets.dart';
import 'toast.dart';

/// 시안의 중복된 서대문구와 양천구는 한 번씩만 표시한다.
class RegionSheet extends StatefulWidget {
  const RegionSheet({super.key, required this.selected});
  final bool selected;
  @override
  State<RegionSheet> createState() => _RegionSheetState();
}

class _RegionSheetState extends State<RegionSheet> {
  static const regions = [
    '전체',
    '강남구',
    '강동구',
    '강북구',
    '강서구',
    '관악구',
    '광진구',
    '구로구',
    '금천구',
    '노원구',
    '도봉구',
    '동작구',
    '마포구',
    '서대문구',
    '서초구',
    '성동구',
    '성북구',
    '송파구',
    '양천구',
    '영등포구',
  ];
  late bool selected = widget.selected;
  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text('지역 선택', style: type(20, FontWeight.bold))),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const DesignIcon('close', size: 28),
              ),
            ],
          ),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                spacing: 8,
                children: [
                  for (int i = 0; i < regions.length; i += 2)
                    Row(
                      spacing: 12,
                      children: [
                        for (final region in regions.skip(i).take(2))
                          Expanded(child: option(region)),
                      ],
                    ),
                ],
              ),
            ),
          ),
          FilledButton(
            onPressed: selected ? () => Navigator.pop(context, true) : null,
            style: FilledButton.styleFrom(
              backgroundColor: Palette.primary,
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text('선택', style: type(18, FontWeight.w500, Colors.white)),
          ),
        ],
      ),
    ),
  );
  Widget option(String region) {
    final active = region == '동작구' && selected;
    return GestureDetector(
      onTap: () {
        if (region != '동작구') {
          showToast(context);
          return;
        }
        setState(() => selected = true);
      },
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: active ? Palette.primary : Palette.line),
          color: active ? Palette.selected : Colors.white,
        ),
        child: Row(
          children: [
            Expanded(child: Text(region, style: type(16, FontWeight.w500))),
            if (active) const Icon(Icons.check, color: Palette.primary),
          ],
        ),
      ),
    );
  }
}
