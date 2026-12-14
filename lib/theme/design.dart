import 'package:flutter/material.dart';

/// 공통 색상 변경 지점. 선택 배경과 CTA 파랑을 분리해 관리한다.
abstract final class Palette {
  static const primary = Color(0xff0257ec),
      background = Color(0xffe7edf1),
      ink = Color(0xff111111),
      muted = Color(0xff767676),
      line = Color(0xffdee3eb),
      selected = Color(0xffe1ecfc);
}

/// Figma의 자간 -2.5%를 논리 픽셀로 변환한다.
TextStyle type(
  double size, [
  FontWeight weight = FontWeight.w600,
  Color color = Palette.ink,
]) => TextStyle(
  fontFamily: 'Pretendard',
  fontSize: size,
  fontWeight: weight,
  letterSpacing: -size * .025,
  height: 1.45,
  color: color,
);
