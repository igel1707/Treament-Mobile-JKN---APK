import 'package:flutter/material.dart';
import 'screens/beranda.dart';
import 'theme.dart';

void main() => runApp(const TreatmentJknApp());

class TreatmentJknApp extends StatelessWidget {
  const TreatmentJknApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Mobile JKN Treatment',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const BerandaPage(),
      );
}
