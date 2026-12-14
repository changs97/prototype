import 'package:flutter/material.dart';

import 'pages/home/home_page.dart';
import 'theme/design.dart';

void main() => runApp(const ClinicApp());

class ClinicApp extends StatelessWidget {
  const ClinicApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: '우리진료',
    theme: ThemeData(
      fontFamily: 'Pretendard',
      scaffoldBackgroundColor: Colors.white,
      colorScheme: ColorScheme.fromSeed(seedColor: Palette.primary),
    ),
    home: const HomePage(),
  );
}
