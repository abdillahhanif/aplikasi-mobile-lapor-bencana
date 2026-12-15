import 'package:flutter/material.dart';
import 'package:aplikasi_mobile_lapor_bencana/pages/form_screen.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color primaryRed = Color.fromARGB(255, 167, 12, 12);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), 
      body: SafeArea(
        top: true,     
        bottom: false, 
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start, 
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 30), 
              Text(
                "Laporkan Bencana",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: MediaQuery.of(context).size.width * 0.065,
                  fontWeight: FontWeight.bold,
                  color: primaryRed,
                  letterSpacing: 0.5,
                ),
              ),

              const SizedBox(height: 6),

              SizedBox(
                width: double.infinity, 
                child: Text(
                  "Dari Lokasi Kejadian Secara\nAkurat Real Time & Mudah.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: MediaQuery.of(context).size.width * 0.038, 
                    fontWeight: FontWeight.normal,
                    color: Colors.black54,
                    height: 1.4,
                  ),
                ),
              ),

              const Spacer(),
              Image.asset(
                'assets/images/petaindonesia-02.png',
                width: MediaQuery.of(context).size.width * 0.9, 
                fit: BoxFit.contain,
              ),

              const Spacer(), // 👈 TRICK 2: Menahan Icon Toa dari bawah agar seimbang di tengah
            ],
          ),
        ),
      ),

      // AREA BAWAH: Kotak grid info didekatkan ke tombol (tapi diberi jeda)
      bottomNavigationBar: SafeArea(
        top: false,    
        bottom: false, 
        child: Padding(
          padding: const EdgeInsets.only(left: 30, right: 30, bottom: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min, 
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 4. BLOK TEKS PENGANTAR
              Text(
                "Data laporan meliputi:",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: MediaQuery.of(context).size.width * 0.036,
                  fontWeight: FontWeight.normal,
                  color: Colors.black54,
                ),
              ),
              
              const SizedBox(height: 14), 

              // 5. DAFTAR FITUR (Grid 2x2)
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 2.3,
                children: [
                  _buildGridFeatureItem(
                    context,
                    icon: Icons.person_outline_rounded,
                    text: "Identitas\nPelapor",
                  ),
                  _buildGridFeatureItem(
                    context,
                    icon: Icons.gavel_rounded,
                    text: "Jenis\nKejadian",
                  ),
                  _buildGridFeatureItem(
                    context,
                    icon: Icons.location_on_outlined,
                    text: "Lokasi & Waktu\nKejadian",
                  ),
                  _buildGridFeatureItem(
                    context,
                    icon: Icons.camera_alt_outlined,
                    text: "Bukti Foto\nKejadian",
                  ),
                ],
              ),

              const SizedBox(height: 25), 

              // 6. TOMBOL UTAMA
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LaporFormScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryRed,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text(
                    "Lapor Sekarang",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper widget untuk item grid 2x2
  Widget _buildGridFeatureItem(BuildContext context, {required IconData icon, required String text}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7), 
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.black.withValues(alpha: 0.03),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 22,
            color: const Color.fromARGB(255, 167, 12, 12),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: MediaQuery.of(context).size.width * 0.033,
                color: Colors.black.withValues(alpha: 0.75), 
                fontWeight: FontWeight.w500,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}