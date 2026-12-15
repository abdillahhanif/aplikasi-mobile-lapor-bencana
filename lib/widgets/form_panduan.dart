import 'package:flutter/material.dart';

class FormPanduan extends StatefulWidget {
  const FormPanduan({super.key});

  @override
  State<FormPanduan> createState() => _FormPanduanState();
}

class _FormPanduanState extends State<FormPanduan> {
  final _isExpanded = [false, false, false, false];

  final _poinPanduanList = [
    {
      'title': 'Validitas Kontak',
      'desc':
          'Pastikan nomor WhatsApp yang Anda masukkan aktif. Tim admin akan memverifikasi kebenaran laporan dengan melakukan panggilan telepon atau panggilan video. Jika nomor gagal dihubungi atau diverifikasi, maka laporan otomatis dinyatakan tidak valid.',
    },
    {
      'title': 'Kelengkapan Isian Data',
      'desc':
          'Setiap form pada laporan wajib terisi. Jika pada kejadian bencana tersebut tidak ada korban jiwa atau kerusakan fisik tertentu, kolom 0 kan.',
    },
    {
      'title': 'Kualitas Bukti Foto',
      'desc':
          'Bukti foto kejadian yang diunggah harus terlihat jelas dan nyata (tidak buram/gelap). Laporan yang dikirim tanpa bukti foto yang jelas akan memperlambat proses penanganan laporan.',
    },
    {
      'title': 'Sanksi Laporan Palsu',
      'desc':
          'Tindakan membuat laporan palsu dapat ditindaklanjuti sebagai tindakan kriminal yang diatur dalam Undang-Undang Nomor 1 Tahun 2024 tentang Perubahan Kedua UU ITE dan KUHP. Laporan palsu yang disengaja akan diproses secara hukum.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    const Color primaryRed = Color.fromARGB(255, 167, 12, 12);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Panduan Pelaporan',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          const SizedBox(height: 8),
          const Text(
            'Mohon baca dan pahami ketentuan validasi laporan dari tim admin sebelum mengirim data.',
            style: TextStyle(fontSize: 14, color: Colors.black54),
          ),
          const SizedBox(height: 25),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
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
                    const Icon(Icons.policy_rounded, size: 22, color: primaryRed),
                    const SizedBox(width: 10),
                    Text(
                      'Syarat & Ketentuan Validasi',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87.withValues(alpha: 0.8),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Divider(height: 1, color: Colors.grey.withValues(alpha: 0.3)),
                ),
                ...List.generate(_poinPanduanList.length, (index) {
                  final item = _poinPanduanList[index];
                  final expanded = _isExpanded[index];
                  return Column(
                    children: [
                      _buildAccordionItem(
                        title: item['title']!,
                        desc: item['desc']!,
                        isExpanded: expanded,
                        iconColor: primaryRed,
                        onTap: () {
                          setState(() {
                            _isExpanded[index] = !expanded;
                          });
                        },
                      ),
                      if (index < _poinPanduanList.length - 1)
                        const SizedBox(height: 12),
                    ],
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccordionItem({
    required String title,
    required String desc,
    required bool isExpanded,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFDFDFD),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    isExpanded ? Icons.remove_rounded : Icons.add_rounded,
                    size: 20,
                    color: iconColor,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Text(
                desc,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.black54,
                  height: 1.4,
                ),
              ),
            ),
        ],
      ),
    );
  }
}