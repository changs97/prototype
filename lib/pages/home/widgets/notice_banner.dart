import 'package:flutter/material.dart';

import '../../../services/notifications.dart';
import '../../../theme/design.dart';
import '../../../widgets/assets.dart';

/// Figma의 두 알림 프레임은 문구와 그림만 다르다.
/// 상단 SafeArea 바로 아래의 Stack에 배치하므로 스크롤해도 카드는 고정된다.
class NoticeBanner extends StatelessWidget {
  const NoticeBanner({super.key, required this.notice, required this.onTap});
  final Notice notice;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    liveRegion: true,
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(color: Color(0x3d000000), blurRadius: 12),
          ],
        ),
        child: Row(
          children: [
            DesignIcon(notice.icon, size: 48),
            const SizedBox(width: 16),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  notice.message,
                  style: type(16).copyWith(height: 1.5),
                ),
              ),
            ),
            const SizedBox(width: 4),
            const DesignIcon('notice_next', size: 32),
          ],
        ),
      ),
    ),
  );
}
