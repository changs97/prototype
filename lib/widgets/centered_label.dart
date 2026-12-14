import 'package:flutter/material.dart';

/// 버튼·탭 전용 한 줄 레이블. 고정 여백 안에서만 크기를 조절한다.
/// 한글 글리프와 폰트의 기본 행간이 달라도 행 위아래에 여백을 균등 분배한다.
class CenteredLabel extends StatelessWidget {
  const CenteredLabel(this.text, this.style, {super.key});
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => FittedBox(
    alignment: Alignment.center,
    fit: BoxFit.scaleDown,
    child: Text(
      text,
      textAlign: TextAlign.center,
      softWrap: false,
      maxLines: 1,
      style: style.copyWith(leadingDistribution: TextLeadingDistribution.even),
    ),
  );
}
