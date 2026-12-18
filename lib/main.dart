import 'package:flutter/material.dart';
import 'screens/beranda.dart';
import 'theme.dart';

void main() => runApp(const TreatmentJknApp());

/// Menutup keyboard setiap kali halaman, dialog, atau sheet dibuka/ditutup.
/// Tanpa ini Flutter mengembalikan fokus ke kolom isian terakhir saat
/// kembali ke halaman, sehingga keyboard terbuka sendiri berulang kali.
class _TutupKeyboard extends NavigatorObserver {
  void _tutup() => FocusManager.instance.primaryFocus?.unfocus();
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => _tutup();
  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => _tutup();
  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) => _tutup();
}

class TreatmentJknApp extends StatelessWidget {
  const TreatmentJknApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Mobile JKN Treatment',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        navigatorObservers: [_TutupKeyboard()],
        builder: (context, child) => GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: child,
        ),
        home: const BerandaPage(),
      );
}
