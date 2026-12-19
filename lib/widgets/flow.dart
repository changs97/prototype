import 'package:flutter/material.dart';

import '../models/clinic.dart';
import '../theme/design.dart';
import 'assets.dart';
import 'centered_label.dart';
import 'toast.dart';
import 'region_sheet.dart';

/// 진료와 약국 선택 단계에서 공유하는 선택 항목.
class ChoiceTile extends StatelessWidget {
  const ChoiceTile(
    this.item,
    this.selected,
    this.onTap, {
    super.key,
    this.compact = false,
  });
  final bool compact;
  final Department item;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      height: compact ? 60 : 58,
      padding: const EdgeInsets.symmetric(horizontal: 11),
      decoration: BoxDecoration(
        color: selected ? Palette.selected : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected ? const Color(0xff6195f1) : Palette.line,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 과목 선택 아이콘은 기존 28 영역을 유지하면서 그림만 확대한다.
          Transform.scale(
            scale: compact ? 32 / 28 : 1,
            child: DesignIcon(item.icon, size: 28),
          ),
          SizedBox(width: compact ? 4 : 8),
          Flexible(
            fit: compact ? FlexFit.tight : FlexFit.loose,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                item.name,
                style: type(18, FontWeight.w600, Colors.black),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// 공통 상단바와 하단 CTA. 본문만 스크롤하고 키보드가 열리면 하단 버튼도 함께 올라간다.
/// 상단 여백은 본문에서 한 번, 하단 여백은 버튼의 배경색 안에서 한 번 적용한다.
class FlowPage extends StatelessWidget {
  const FlowPage({
    super.key,
    required this.body,
    required this.next,
    this.title = '',
    this.label = '다음',
    this.progress,
    this.back,
    this.compactInput = false,
  });

  /// 가로 화면에서 키보드가 본문을 덮을 때 입력창과 다음 버튼을 우선한다.
  final bool compactInput;
  final Widget body;
  final VoidCallback? next, back;
  final String title, label;
  final double? progress;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: Column(
        children: [
          if (title.isNotEmpty && !compactInput)
            SizedBox(
              height: 56,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: const Alignment(-1, 0),
                    child: Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: IconButton(
                        onPressed: back ?? () => Navigator.maybePop(context),
                        icon: const DesignIcon('back'),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 58),
                    child: CenteredLabel(title, type(16)),
                  ),
                ],
              ),
            ),
          if (progress != null && !compactInput)
            Container(
              height: 12,
              alignment: Alignment.centerLeft,
              color: const Color(0xfff5f8fa),
              child: FractionallySizedBox(
                widthFactor: progress,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    color: Palette.primary,
                    borderRadius: BorderRadius.horizontal(
                      right: Radius.circular(6),
                    ),
                  ),
                  child: SizedBox.expand(),
                ),
              ),
            ),
          Expanded(
            child: ListView(
              key: ValueKey(progress),
              padding: EdgeInsets.fromLTRB(
                20,
                compactInput
                    ? 4
                    : title.isEmpty
                    ? 135
                    : 40,
                20,
                compactInput ? 4 : 24,
              ),
              children: [body],
            ),
          ),
          ColoredBox(
            color: next == null ? Palette.line : Palette.primary,
            child: SafeArea(
              top: false,
              child: TextButton(
                onPressed: next,
                style: TextButton.styleFrom(
                  fixedSize: Size.fromHeight(compactInput ? 48 : 56),
                  minimumSize: Size(double.infinity, compactInput ? 48 : 56),
                  padding: EdgeInsets.zero,
                ),
                child: CenteredLabel(
                  label,
                  type(18, FontWeight.bold, Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class CompletionView extends StatelessWidget {
  const CompletionView(this.title, this.asset, this.detail, {super.key});
  final String title, asset, detail;
  @override
  Widget build(BuildContext context) => Column(
    spacing: 40,
    children: [
      Text(
        title,
        textAlign: TextAlign.center,
        style: type(24, FontWeight.bold, Colors.black),
      ),
      Photo(asset, 199, 199),
      Text(
        detail,
        textAlign: TextAlign.center,
        style: type(20, FontWeight.w500, const Color(0xff212121)),
      ),
    ],
  );
}

/// 직접 선택 시 상세 바텀시트를 확인한 뒤에만 목록 인덱스를 반환한다.
class ProviderListPage extends StatefulWidget {
  const ProviderListPage({super.key, required this.pharmacy});
  final bool pharmacy;
  @override
  State<ProviderListPage> createState() => _ProviderListPageState();
}

class _ProviderListPageState extends State<ProviderListPage> {
  bool dongjak = false;
  bool get pharmacy => widget.pharmacy;
  Future<void> selectRegion() async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      constraints: const BoxConstraints(maxWidth: 520),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => RegionSheet(selected: dongjak),
    );
    if (mounted && result == true) setState(() => dongjak = true);
  }

  @override
  Widget build(BuildContext context) {
    final items = pharmacy ? pharmacies : doctors;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        surfaceTintColor: Colors.transparent,
        backgroundColor: Colors.white,
        actionsPadding: const EdgeInsets.only(right: 10),
        automaticallyImplyLeading: false,
        title: Text('직접 선택하기', style: type(16)),
        actions: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const DesignIcon('close', size: 28),
          ),
        ],
      ),
      // 상단은 AppBar가 처리한다. 마지막 행은 시스템 제스처 영역 밖까지 스크롤한다.
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!pharmacy)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(77, 34),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    side: BorderSide(
                      color: dongjak ? Palette.primary : Palette.line,
                    ),
                  ),
                  onPressed: selectRegion,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        dongjak ? '동작구' : '지역',
                        style: type(
                          16,
                          FontWeight.w500,
                          dongjak ? Palette.primary : Palette.ink,
                        ),
                      ),
                      const Icon(Icons.keyboard_arrow_down),
                    ],
                  ),
                ),
              ),
            Expanded(
              child: ListView.separated(
                key: ValueKey(dongjak),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                itemCount: dongjak ? dongjakDoctors.length : items.length,
                separatorBuilder: (_, i) => const SizedBox(height: 32),
                itemBuilder: (context, row) {
                  final i = dongjak ? dongjakDoctors[row] : row;
                  final item = items[i];
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () async {
                      final ok = await showModalBottomSheet<bool>(
                        context: context,
                        sheetAnimationStyle: AnimationStyle(
                          duration: const Duration(milliseconds: 300),
                          reverseDuration: const Duration(milliseconds: 220),
                        ),
                        backgroundColor: Colors.white,
                        isScrollControlled: true,
                        constraints: const BoxConstraints(maxWidth: 520),
                        useSafeArea: true,
                        barrierColor: Colors.black.withValues(alpha: .5),
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(20),
                          ),
                        ),
                        builder: (_) => LocationSheet(item, pharmacy, i),
                      );
                      if (ok == true && context.mounted) {
                        Navigator.pop(context, i);
                      }
                    },
                    child: Row(
                      spacing: 14,
                      children: [
                        Photo(
                          providerPhoto(i, pharmacy: pharmacy),
                          88,
                          88,
                          radius: 8,
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                pharmacy ? item.$1 : item.$2,
                                style: pharmacy
                                    ? type(18)
                                    : type(16).copyWith(height: 1.5),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                pharmacy ? item.$2 : item.$1,
                                style: type(
                                  pharmacy ? 14 : 16,
                                  FontWeight.w500,
                                  const Color(0xff505050),
                                ).copyWith(height: pharmacy ? 20 / 14 : 1.5),
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                children: [
                                  if (pharmacy)
                                    InfoBadge(item.$3)
                                  else ...[
                                    if (specialties[i].isNotEmpty)
                                      InfoBadge(specialties[i]),
                                    if (item.$3.contains('분'))
                                      InfoBadge(item.$3, blue: true),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class InfoBadge extends StatelessWidget {
  const InfoBadge(this.label, {super.key, this.blue = false});
  final String label;
  final bool blue;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color: blue ? const Color(0xffd2e1fc) : const Color(0xffeef1f5),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      label,
      style: type(14, FontWeight.w500, blue ? Palette.primary : Palette.ink),
    ),
  );
}

/// 지역 필터 적용 후에도 원본 인덱스로 전문과목을 표시한다.
class LocationSheet extends StatelessWidget {
  const LocationSheet(this.item, this.pharmacy, this.index, {super.key});
  final (String, String, String) item;
  final bool pharmacy;
  final int index;
  // 시스템 영역과 디자인 여백을 더한다. 제스처 바가 없는 기기도 최소 20을 유지한다.
  static const bottomGap = 20.0;
  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    maintainBottomViewPadding: true,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, bottomGap),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 가로 화면과 큰 글자에서도 선택 버튼은 고정하고 본문과 사진만 스크롤한다.
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(top: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          pharmacy
                              ? item.$1
                              : index == 3
                              ? '퀴앤코플러스이비인후과'
                              : item.$2,
                          style: type(
                            20,
                            FontWeight.bold,
                          ).copyWith(height: 1.4),
                        ),
                      ),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => Navigator.pop(context),
                        child: const DesignIcon('close', size: 28),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (pharmacy)
                    Text(
                      item.$2,
                      style: type(16, FontWeight.w500).copyWith(height: 1.5),
                    )
                  else ...[
                    Text(item.$1, style: type(18)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        InfoBadge(specialties[index]),
                        if (item.$3.isNotEmpty) InfoBadge(item.$3, blue: true),
                      ],
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    spacing: 4,
                    children: [
                      const DesignIcon('location', size: 20),
                      Text(
                        pharmacy ? item.$3 : '50m',
                        style: type(
                          16,
                          FontWeight.w500,
                          const Color(0xff505050),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () => showToast(context),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Photo(
                        providerPhoto(index, pharmacy: pharmacy, detail: true),
                        double.infinity,
                        double.infinity,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // 시트가 거의 안착한 뒤에만 버튼을 드러낸다. 별도 타이머 없이
          // 같은 경로 애니메이션을 거꾸로 따라가므로 닫기와 드래그에도 동기화된다.
          AnimatedBuilder(
            animation: ModalRoute.of(context)!.animation!,
            builder: (context, child) => IgnorePointer(
              ignoring: !ModalRoute.of(context)!.animation!.isCompleted,
              child: child,
            ),
            child: FadeTransition(
              key: const ValueKey('location-action'),
              opacity: ModalRoute.of(context)!.animation!.drive(
                CurveTween(
                  curve: const Interval(.60, 1, curve: Curves.easeInOut),
                ),
              ),
              child: FilledButton(
                onPressed: () => Navigator.pop(context, true),
                style: FilledButton.styleFrom(
                  backgroundColor: Palette.primary,
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  '선택',
                  style: type(18, FontWeight.w500, Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
