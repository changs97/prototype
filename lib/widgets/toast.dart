import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/design.dart';

OverlayEntry? _visible;
Timer? _timeout;

/// 바텀시트 위에서도 보이고 연속 탭 시 쌓이지 않도록 하나만 유지한다.
void showToast(BuildContext context, [String message = '아직 구현되지 않은 기능입니다.']) {
  dismissToast();
  final entry = OverlayEntry(
    builder: (context) => Positioned(
      bottom:
          MediaQuery.viewInsetsOf(context).bottom +
          MediaQuery.paddingOf(context).bottom +
          80,
      left: 20,
      right: 20,
      child: IgnorePointer(
        child: Center(
          child: Material(
            color: const Color(0xed242429),
            borderRadius: BorderRadius.circular(24),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: type(14, FontWeight.w500, Colors.white),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  Overlay.of(context, rootOverlay: true).insert(entry);
  _visible = entry;
  _timeout = Timer(const Duration(milliseconds: 1600), dismissToast);
}

void dismissToast() {
  _timeout?.cancel();
  _visible?.remove();
  _visible?.dispose();
  _visible = null;
}
