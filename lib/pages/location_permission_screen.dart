import 'package:flutter/material.dart';
import 'camera_permission_screen.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';

class LocationPermissionScreen extends StatelessWidget {
  const LocationPermissionScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
                  Icons.location_on,
                  size: 70,
                  color: Color.fromARGB(255, 167, 12, 12),
                ),
              ),

              const SizedBox(height: 35),

              Text(
                "Aktifkan Lokasi",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: MediaQuery.of(context).size.width * 0.07,
                  fontWeight: FontWeight.bold,
                  color: const Color.fromARGB(255, 167, 12, 12),
                ),
              ),

              const SizedBox(height: 5),

              Text(
                "Untuk melaporkan bencana secara akurat, izinkan aplikasi mengakses lokasi anda.",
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
                    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
                    if (!serviceEnabled) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Mohon aktifkan GPS/Layanan Lokasi di HP Anda.")),
                        );
                      }
                      await Geolocator.openLocationSettings();
                      return;
                    }
                    PermissionStatus status = await Permission.location.request();

                    if (status.isGranted) {
                      if (context.mounted) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const CameraPermissionScreen(),
                          ),
                        );
                      }
                    } else if (status.isPermanentlyDenied) {
                      openAppSettings();
                    } else {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Akses lokasi ditolak. Mohon izinkan untuk melanjutkan."),
                            backgroundColor: Colors.orange,
                          ),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 167, 12, 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text(
                    "Aktifkan Lokasi",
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
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CameraPermissionScreen(),
                    ),
                  );
                },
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