import 'package:flutter/material.dart';

import '../../models/clinic.dart';
import '../../theme/design.dart';
import '../../widgets/assets.dart';
import '../../widgets/flow.dart';

/// 입력값은 신청을 마칠 때까지 이 페이지에서만 보관한다.
class ConsultationPage extends StatefulWidget {
  const ConsultationPage({super.key, this.initial, this.onDoctor});
  final ValueChanged<int>? onDoctor;
  final Department? initial;
  @override
  State<ConsultationPage> createState() => _ConsultationPageState();
}

class _ConsultationPageState extends State<ConsultationPage> {
  // 0 과목 → 1 증상 → 2 의사 선택 → 3 확인 → 4 신청 완료.
  // 확인 화면도 같은 Department를 넘겨 이름과 아이콘이 따로 바뀌지 않게 한다.
  // 홈에서 과목을 정한 경우 증상 입력이 첫 화면이며 뒤로 가면 홈으로 돌아간다.
  late final int firstStep = widget.initial == null ? 0 : 1;
  late int step = firstStep;
  late Department? department = widget.initial;
  final symptoms = TextEditingController();
  bool? direct;
  int doctor = 0;
  @override
  void dispose() {
    symptoms.dispose();
    super.dispose();
  }

  Future<void> next() async {
    FocusScope.of(context).unfocus();
    if (step == 4) {
      widget.onDoctor?.call(direct == true ? doctor : recommendedDoctor);
      Navigator.pop(context, true);
      return;
    }
    if (step == 2 && direct == true) {
      final index = await Navigator.push<int>(
        context,
        MaterialPageRoute(
          builder: (_) => const ProviderListPage(pharmacy: false),
        ),
      );
      if (!mounted || index == null) return;
      doctor = index;
    }
    setState(() => step++);
  }

  void back() {
    if (step == firstStep) {
      Navigator.pop(context);
    } else {
      setState(() => step--);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (step == 4) {
      return FlowPage(
        next: next,
        label: '확인',
        body: const CompletionView(
          '신청이 완료되었습니다.',
          'requested',
          '진료는 전화로 진행됩니다!\n곧 전화가 오니 꼭 받아주세요.',
        ),
      );
    }
    // Scaffold가 키보드 높이를 차감하기 전의 실제 사용 가능 공간이다.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final available =
        MediaQuery.sizeOf(context).height -
        MediaQuery.paddingOf(context).top -
        keyboard;
    final compact = keyboard > 0 && available < 260;
    return PopScope(
      canPop: step == firstStep,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) back();
      },
      child: FlowPage(
        title: '진료 신청하기',
        compactInput: compact,
        back: back,
        // 시안의 마지막 진행 막대도 폭 357에서 멈춘다.
        progress: const [94, 188, 282, 357][step] / 375,
        label: step == 3 ? '신청 하기' : '다음',
        next: (step == 0 && department == null) || (step == 2 && direct == null)
            ? null
            : next,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: step == 0 ? 12 : 20,
          children: [
            if (!compact)
              Text(
                [
                  '어떤 과목의 진료가 필요하신가요?',
                  '어떤 증상이 있으신가요?',
                  '어떤 의사에게 진료받으시겠어요?',
                  '입력한 정보를 확인해주세요',
                ][step],
                textAlign: TextAlign.center,
                style: type(20, FontWeight.bold, Colors.black),
              ),
            if (!compact) SizedBox(height: step == 0 ? 15 : 0),
            if (step == 0)
              for (int i = 0; i < departments.length; i += 2)
                Row(
                  spacing: 8,
                  children: [
                    for (final item in departments.skip(i).take(2))
                      Expanded(
                        child: ChoiceTile(
                          item,
                          item == department,
                          () => setState(() => department = item),
                          compact: true,
                        ),
                      ),
                  ],
                ),
            if (step == 1)
              SymptomField(
                key: const ValueKey('symptoms'),
                controller: symptoms,
                height: compact ? (available - 56).clamp(44.0, 130.0) : 130,
              ),
            if (step == 2) ...[
              ChoiceTile(
                (name: '추천 의사에게 받을게요', icon: 'recommend'),
                direct == false,
                () => setState(() => direct = false),
              ),
              ChoiceTile(
                (name: '직접 선택할게요', icon: 'choose'),
                direct == true,
                () => setState(() => direct = true),
              ),
            ],
            if (step == 3)
              ConsultationSummary(
                department: department!,
                doctorIcon: direct == true ? "choose" : "recommend",
                symptoms: symptoms,
                doctor: direct == true ? doctors[doctor].$1 : '추천 의사에게 받을게요',
              ),
          ],
        ),
      ),
    );
  }
}

/// 입력 단계와 확인 단계는 같은 컨트롤러를 공유한다. 확인 단계에서만 읽기 전용이다.
class SymptomField extends StatelessWidget {
  const SymptomField({
    super.key,
    required this.controller,
    this.readOnly = false,
    this.height = 130,
  });
  final TextEditingController controller;
  final bool readOnly;
  final double height;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: TextField(
      controller: controller,
      autofocus: !readOnly,
      readOnly: readOnly,
      expands: true,
      maxLines: null,
      minLines: null,
      textAlignVertical: TextAlignVertical.top,
      style: type(16, FontWeight.w500),
      cursorColor: Palette.primary,
      decoration: InputDecoration(
        contentPadding: EdgeInsets.symmetric(
          horizontal: 17,
          vertical: height < 90 ? 5 : 17,
        ),
        hintText: readOnly ? null : '증상을 간단히 입력해 주세요.',
        hintStyle: type(16, FontWeight.w500, Palette.muted),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Palette.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Palette.line),
        ),
      ),
    ),
  );
}

class ConsultationSummary extends StatelessWidget {
  const ConsultationSummary({
    super.key,
    required this.department,
    required this.symptoms,
    required this.doctor,
    required this.doctorIcon,
  });
  final Department department;
  final String doctor, doctorIcon;
  final TextEditingController symptoms;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SummaryRow('진료 과목', department.name, department.icon),
      const SizedBox(height: 24),
      Text('증상', style: type(18, FontWeight.bold)),
      const SizedBox(height: 12),
      SymptomField(controller: symptoms, readOnly: true),
      const SizedBox(height: 24),
      SummaryRow('진료 의사', doctor, doctorIcon),
    ],
  );
}

class SummaryRow extends StatelessWidget {
  const SummaryRow(this.label, this.value, this.icon, {super.key});
  final String label, value, icon;
  @override
  Widget build(BuildContext context) => Row(
    spacing: 4,
    children: [
      SizedBox(width: 73, child: Text(label, style: type(18, FontWeight.bold))),
      DesignIcon(icon, size: 20),
      Flexible(
        child: Text(value, style: type(18, FontWeight.w600, Palette.primary)),
      ),
    ],
  );
}
