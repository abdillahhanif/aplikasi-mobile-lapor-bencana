import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';

class FormPreview extends StatelessWidget {
  final TextEditingController namaController;
  final TextEditingController whatsappController;
  final String? jenisBencana;
  final String? waktuKejadian;
  final String? provinsi;
  final TextEditingController alamatController;
  final XFile? fotoSapi; 
  final TextEditingController meninggalController;
  final TextEditingController lukaBeratController;
  final TextEditingController lukaRinganController;
  final TextEditingController rusakBeratRumahController;
  final TextEditingController rusakSedangRumahController;
  final TextEditingController rusakRinganRumahController;
  final TextEditingController rusakMasjidController;
  final TextEditingController rusakSekolahController;
  final TextEditingController rusakFaskesController;
  final TextEditingController rusakInfrastrukturController;

  const FormPreview({
    super.key,
    required this.namaController,
    required this.whatsappController,
    required this.jenisBencana,
    required this.waktuKejadian,
    required this.provinsi,
    required this.alamatController,
    required this.fotoSapi,
    required this.meninggalController,
    required this.lukaBeratController,
    required this.lukaRinganController,
    required this.rusakBeratRumahController,
    required this.rusakSedangRumahController,
    required this.rusakRinganRumahController,
    required this.rusakMasjidController,
    required this.rusakSekolahController,
    required this.rusakFaskesController,
    required this.rusakInfrastrukturController,
  });

  @override
  Widget build(BuildContext context) {
    const Color primaryRed = Color.fromARGB(255, 167, 12, 12);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Review Laporan", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87)),
          const SizedBox(height: 8),
          const Text("Periksa kembali kebenaran data yang Anda input sebelum dikirimkan ke sistem pusat.", style: TextStyle(fontSize: 14, color: Colors.black54)),
          const SizedBox(height: 25),
          _buildPreviewCard(
            title: "Identitas Pelapor",
            icon: Icons.person_pin_rounded,
            primaryRed: primaryRed,
            children: [
              _buildTextRow("Nama Lengkap", namaController.text),
              _buildTextRow("Nomor WhatsApp", whatsappController.text),
            ],
          ),
          const SizedBox(height: 16),
          _buildPreviewCard(
            title: "Informasi Kejadian",
            icon: Icons.warning_amber_rounded,
            primaryRed: primaryRed,
            children: [
              _buildTextRow("Jenis Bencana", jenisBencana ?? "-"),
              _buildTextRow("Waktu Kejadian", waktuKejadian ?? "-"),
            ],
          ),
          const SizedBox(height: 16),
          _buildPreviewCard(
            title: "Lokasi Bencana",
            icon: Icons.pin_drop_rounded,
            primaryRed: primaryRed,
            children: [
              _buildTextRow("Provinsi", provinsi ?? "-"),
              _buildTextRow("Alamat Detail", alamatController.text),
            ],
          ),
          const SizedBox(height: 16),
          _buildPreviewCard(
            title: "Estimasi Dampak & Bukti",
            icon: Icons.analytics_rounded,
            primaryRed: primaryRed,
            children: [
              const Text("📸 Foto Bukti Lapangan:", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black54)),
              const SizedBox(height: 8),
              fotoSapi != null
                  ? Container(
                      width: double.infinity,
                      height: 150,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        image: DecorationImage(image: FileImage(File(fotoSapi!.path)), fit: BoxFit.cover),
                      ),
                    )
                  : const Text("❌ Tidak ada foto bukti", style: TextStyle(fontSize: 13, color: Colors.redAccent, fontWeight: FontWeight.w500)),
              
              const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider(height: 1)),
              
              const Text("👥 Korban Jiwa:", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black54)),
              _buildTextRow("Meninggal Dunia", "${_parseZero(meninggalController.text)} Jiwa"),
              _buildTextRow("Luka Berat ", "${_parseZero(lukaBeratController.text)} Jiwa"),
              _buildTextRow("Luka Ringan ", "${_parseZero(lukaRinganController.text)} Jiwa"),
              
              const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider(height: 1)),
              
              const Text("🏠 Kerusakan Fisik:", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black54)),
              _buildTextRow("Rumah Rusak Berat", "${_parseZero(rusakBeratRumahController.text)} Unit"),
              _buildTextRow("Rumah Rusak Sedang", "${_parseZero(rusakSedangRumahController.text)} Unit"),
              _buildTextRow("Rumah Rusak Ringan", "${_parseZero(rusakRinganRumahController.text)} Unit"),
              _buildTextRow("Tempat Ibadah", "${_parseZero(rusakMasjidController.text)} Unit"),
              _buildTextRow("Gedung Sekolah", "${_parseZero(rusakSekolahController.text)} Unit"),
              _buildTextRow("Fasilitas Kesehatan", "${_parseZero(rusakFaskesController.text)} Unit"),
              _buildTextRow("Infrastruktur Jalan", "${_parseZero(rusakInfrastrukturController.text)} Unit"),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildPreviewCard({required String title, required IconData icon, required Color primaryRed, required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1.2), 
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: primaryRed),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
            ],
          ),
          const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Divider(height: 1, thickness: 1)),
          ...children,
        ],
      ),
    );
  }
  Widget _buildTextRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: Colors.black54, fontWeight: FontWeight.w500)),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              value.isEmpty ? "-" : value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontSize: 13, color: Colors.black87, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
  String _parseZero(String text) => text.trim().isEmpty ? "0" : text;
}