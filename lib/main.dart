import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:aplikasi_mobile_lapor_bencana/pages/splash_screen.dart';
import 'package:aplikasi_mobile_lapor_bencana/pages/form_screen.dart';
import 'package:aplikasi_mobile_lapor_bencana/pages/status_laporan_screen.dart';
import 'package:aplikasi_mobile_lapor_bencana/helpers/database_helper.dart'; 

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: [SystemUiOverlay.top], 
  );
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent, 
    statusBarIconBrightness: Brightness.dark, 
    systemNavigationBarColor: Colors.transparent, 
  ));
  debugPrint("=== MENCOBA INISIALISASI SQLITE ===");
  await DatabaseHelper.instance.database;
  debugPrint("=== SQLITE BERHASIL DIAKTIFKAN DAN SIAP DIGUNAKAN ===");

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Lapor Bencana',
      theme: ThemeData(
        primarySwatch: Colors.red,
        useMaterial3: true, 
      ),
      home: const SplashScreen(), 
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/form': (context) => const LaporFormScreen(),
        '/status': (context) => const StatusLaporScreen(),
      },
    );
  }
}