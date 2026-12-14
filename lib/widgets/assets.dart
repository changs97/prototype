import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Figma에서 내보낸 벡터와 이미지 기반 아이콘의 공통 진입점.
class DesignIcon extends StatelessWidget {
  const DesignIcon(this.name, {super.key, this.size = 24});
  // 단색 선과 도형은 SVG, Figma의 이미지 채우기는 실제 PNG로 렌더링한다.
  // 벡터를 추가할 때만 이 목록에 등록한다. PNG는 같은 이름의 2.0x/3.0x도 준비한다.
  static const vectors = {
    'answer',
    'back',
    'bell',
    'close',
    'decline',
    'hangup',
    'history',
    'home',
    'location',
    'notice_next',
    'profile',
  };
  final String name;
  final double size;
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: vectors.contains(name)
        ? SvgPicture.asset('assets/icons/$name.svg')
        : Image.asset(
            'assets/icons/$name.png',
            filterQuality: FilterQuality.medium,
          ),
  );
}

/// Flutter가 1x, 2x, 3x 중 화면 밀도에 맞는 파일을 선택한다.
class Photo extends StatelessWidget {
  const Photo(this.name, this.width, this.height, {super.key, this.radius = 0});
  final String name;
  final double width, height, radius;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: Image.asset(
      'assets/images/$name.png',
      width: width,
      height: height,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.medium,
    ),
  );
}
