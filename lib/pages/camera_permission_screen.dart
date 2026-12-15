import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'onboarding_screen.dart';

class CameraPermissionScreen extends StatelessWidget {
  const CameraPermissionScreen({super.key});

  void _goToOnboarding(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const OnboardingScreen()),
    );
  }

  void _showManualPermissionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("Izin Kamera Diperlukan"),
        content: const Text(
            "Sepertinya Anda menolak izin kamera secara permanen. Mohon aktifkan izin secara manual di Pengaturan agar dapat mengambil foto laporan."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 167, 12, 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
            onPressed: () {
              openAppSettings();
              Navigator.pop(context);
            },
            child: const Text("Buka Pengaturan", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryRed = Color.fromARGB(255, 167, 12, 12);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        top: false,    
        bottom: false, 
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: const Color.fromARGB(25, 167, 12, 12),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: const Icon(
                  Icons.camera_alt, 
                  size: 70,
                  color: primaryRed,
                ),
              ),

              const SizedBox(height: 35),
              Text(
                "Akses Kamera",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: MediaQuery.of(context).size.width * 0.07,
                  fontWeight: FontWeight.bold,
                  color: primaryRed,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                "Izin kamera diperlukan agar Anda dapat mengambil foto bukti kejadian bencana secara langsung dan akurat.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: MediaQuery.of(context).size.width * 0.04,
                  color: Colors.black54,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      ),

      bottomNavigationBar: SafeArea(
        top: false,  
        bottom: false, 
        child: Padding(
          padding: const EdgeInsets.only(left: 30, right: 30, bottom: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () async {
                    PermissionStatus status = await Permission.camera.request();

                    if (status.isGranted) {
                      if (context.mounted) _goToOnboarding(context);
                    } else if (status.isPermanentlyDenied) {
                      if (context.mounted) _showManualPermissionDialog(context);
                    } else {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Akses kamera ditolak."),
                            backgroundColor: Colors.orange,
                          ),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryRed,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text(
                    "Aktifkan Kamera",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 5),
              TextButton(
                onPressed: () => _goToOnboarding(context),
                child: const Text(
                  "Jangan Sekarang",
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.black54,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}