import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'home_page.dart';
import 'services/history_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HistoryService.instance.load();
  runApp(const MyApp());
}

class AppColors {
  static const primary = Color(0xFF02929A);
  static const primaryDark = Color(0xFF014F52);
  static const bg = Color(0xFFF4FAFA);
  static const accent = Color(0xFF00D9C0);
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "QR Studio",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: AppColors.primary,
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.bg,
        textTheme: GoogleFonts.plusJakartaSansTextTheme(),
      ),
      home: const HomePage(),
    );
  }
}
