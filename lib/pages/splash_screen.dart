import 'package:flutter/material.dart';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'location_permission_screen.dart';
import 'status_laporan_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 6), () {
      _cekStatusDanPindahHalaman();
    });
  }

  Future<void> _cekStatusDanPindahHalaman() async {
    final prefs = await SharedPreferences.getInstance();
    final bool sudahLapor = prefs.getBool('sudahLapor') ?? false;

    if (!mounted) return;

    if (sudahLapor) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const StatusLaporScreen()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LocationPermissionScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      body: Stack(
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/SiLabenLL1.png',
                  width: MediaQuery.of(context).size.width * 0.6,
                ),

                const SizedBox(height: 6),
                Text(
                  "Sistem Informasi Lapor Bencana",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: MediaQuery.of(context).size.width * 0.04,
                    height: 1.5,
                  ),
                ),

              ],
            ),
          ),

          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 40.0), 
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/images/UPI.png', 
                    height: 40,
                  ),
                  
                  const SizedBox(width: 20), 
                  Image.asset(
                    'assets/images/BPBD.png', 
                    height: 50,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}