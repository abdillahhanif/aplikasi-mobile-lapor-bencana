import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:http/http.dart' as http; 
import 'dart:convert'; 
import 'dart:io'; 

class StatusLaporScreen extends StatefulWidget {
  const StatusLaporScreen({super.key});

  @override
  State<StatusLaporScreen> createState() => _StatusLaporScreenState();
}

class _StatusLaporScreenState extends State<StatusLaporScreen> with TickerProviderStateMixin {
  String tanggalKirim = "...";
  String jamKirim = "...";
  String tipeBencana = "...";
  String namaPelapor = "...";
  String nomorTelepon = "...";
  String waktuDikirim = "-";
  String waktuDivalidasi = "-";
  String waktuDipublish = "-";
  String provinsiBencana = "...";
  String kotaKabupatenBencana = "...";
  String kecamatanBencana = "...";
  String lokasiLengkap = "...";
  String pathFotoBencana = "";
  int statusBencana = 1; 
  bool apakahOffline = false;
  final Color primaryRed = const Color.fromARGB(255, 167, 12, 12);
  AnimationController? _pulseController;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  bool _sedangProsesSinkron = false;

  @override
  void initState() {
    super.initState();
    _muatDataLaporan();
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> results) {
      bool adaKoneksiInternet = results.contains(ConnectivityResult.wifi) || 
                                results.contains(ConnectivityResult.mobile);
      
      if (adaKoneksiInternet && apakahOffline == true) {
        debugPrint("⚡ SAKLAR OTOMATIS JALAN: Internet aktif, memicu sinkronisasi data & foto...");
        _eksekusiSinkronisasiOtomatis(); 
      }
    });

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _pulseController?.repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController?.dispose();
    _connectivitySubscription?.cancel(); 
    super.dispose();
  }

  Future<void> _muatDataLaporan() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      tanggalKirim = prefs.getString('tglLapor') ?? "-";
      jamKirim = prefs.getString('jamLapor') ?? "-";
      tipeBencana = prefs.getString('jenisBencanaLapor') ?? "-";
      namaPelapor = prefs.getString('namaPelapor') ?? "-"; 
      nomorTelepon = prefs.getString('noTelpPelapor') ?? "-";
      
      provinsiBencana = prefs.getString('provinsiLapor') ?? "-";
      kotaKabupatenBencana = prefs.getString('kotaLapor') ?? "-";
      kecamatanBencana = prefs.getString('kecamatanLapor') ?? "-";
      lokasiLengkap = prefs.getString('lokasiLapor') ?? "Wilayah Kejadian";
 
      pathFotoBencana = prefs.getString('fotoLapor') ?? ""; 

      apakahOffline = prefs.getBool('isOfflineStatus') ?? false;
      
      if (apakahOffline) {
        statusBencana = 1; 
      } else {
        statusBencana = 2; 
      }
    });
    _ambilStatusTerbaru();
  }

  String _formatJam(String? jamRaw) {
    if (jamRaw == null || jamRaw == "-") return "-";
    String jamTeks = jamRaw.toString();
    if (jamTeks.contains("T")) {
      jamTeks = jamTeks.replaceAll("T", " ");
      if (jamTeks.length >= 19) {
        jamTeks = jamTeks.substring(0, 19);
      }
    }
    return jamTeks;
  }

  Future<void> _ambilStatusTerbaru() async {
    if (apakahOffline) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      int? idLaporan = prefs.getInt('idLaporanPusat') ?? 1;
      String url = "https://---------/api/status-laporan/$idLaporan";
      final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        String statusDariServer = (data['status'] ?? 'pending').toString().toLowerCase().trim();
        debugPrint("🔍 ISI STATUS ASLI DARI SERVER LARAVEL: '$statusDariServer'");
        String jamKirimRaw = data['created_at'] ?? "-";
        String jamValidasiRaw = data['validated_at'] ?? "-";
        String jamPublishRaw = data['published_at'] ?? "-";
        debugPrint("📅 RAW DATA DB -> Kirim: $jamKirimRaw, Valid: $jamValidasiRaw, Publish: $jamPublishRaw");

        setState(() {
          waktuDikirim = _formatJam(jamKirimRaw);
          waktuDivalidasi = _formatJam(jamValidasiRaw);
          waktuDipublish = _formatJam(jamPublishRaw);
          if (waktuDikirim != "-") {
            jamKirim = waktuDikirim.length > 11 ? waktuDikirim.substring(11) : waktuDikirim;
          }

          if (statusDariServer == 'published') {
            statusBencana = 4; 
          } else if (statusDariServer == 'validated') {
            statusBencana = 3; 
          } else {
            statusBencana = 2; 
          }
        });
        debugPrint("🔄 STATUS LIVE UPDATED: Nilai statusBencana sekarang = $statusBencana");
        debugPrint("⏰ LIVE TIME -> Kirim: $waktuDikirim, Valid: $waktuDivalidasi, Publish: $waktuDipublish");
      }
    } catch (e) {
      debugPrint("❌ GAGAL CEK STATUS LIVE: $e");
    }
  }

  Future<void> _eksekusiSinkronisasiOtomatis() async {
    if (_sedangProsesSinkron) {
      debugPrint("⏳ SINKRONISASI DIABAIKAN: Proses kirim data masih berjalan...");
      return; 
    }

    try {
      _sedangProsesSinkron = true;
      debugPrint("🔄 MEMULAI SINKRONISASI: Mengemas data multipart...");

      String urlLaravel = "--------------------------------------------";
      var request = http.MultipartRequest('POST', Uri.parse(urlLaravel));

      request.fields['nama_pelapor'] = namaPelapor;
      request.fields['nomor_telepon'] = nomorTelepon;
      request.fields['jenis_bencana'] = tipeBencana;
      request.fields['tanggal_kirim'] = tanggalKirim;
      request.fields['jam_kirim'] = jamKirim;
      request.fields['lokasi'] = lokasiLengkap;
      request.fields['provinsi'] = provinsiBencana;
      request.fields['kabupaten'] = kotaKabupatenBencana;
      request.fields['kecamatan'] = kecamatanBencana;
      request.fields['gps_koordinat'] = "-";
      request.fields['korban_meninggal'] = "0";
      request.fields['korban_luka_berat'] = "0";
      request.fields['korban_luka_ringan'] = "0";
      request.fields['rusak_berat_rumah'] = "0";
      request.fields['rusak_sedang_rumah'] = "0";
      request.fields['rusak_ringan_rumah'] = "0";
      request.fields['rusak_rumah_ibadah'] = "0";
      request.fields['rusak_sekolah'] = "0";
      request.fields['rusak_faskes'] = "0";
      request.fields['rusak_infrastruktur'] = "0";
      request.fields['status'] = 'pending';

      if (pathFotoBencana.isNotEmpty && File(pathFotoBencana).existsSync()) {
        request.files.add(await http.MultipartFile.fromPath(
          'foto', 
          pathFotoBencana,
        ));
        debugPrint("📸 FOTO BERHASIL DICANTUMKAN: $pathFotoBencana");
      }

      var streamedResponse = await request.send().timeout(const Duration(seconds: 15));
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        debugPrint("✅ SINKRONISASI REAL SUKSES: Laravel merespon dengan kode ${response.statusCode}");
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isOfflineStatus', false);

        setState(() {
          apakahOffline = false;
          statusBencana = 2; 
        });
        _sedangProsesSinkron = false; 

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("⚡ DATA & FOTO SINKRON! Laporan otomatis sukses masuk ke database pusat."),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 4),
            ),
          );
        }
        _ambilStatusTerbaru();
      } else {
        debugPrint("❌ SINKRONISASI DI-REJECT LARAVEL: Status Code ${response.statusCode}");
        _sedangProsesSinkron = false;
      }
    } catch (e) {
      debugPrint("❌ SINKRONISASI GAGAL TOTAL: Server mati / salah IP. Error: $e");
      _sedangProsesSinkron = false;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("❌ Gagal Sinkronisasi Otomatis: Hubungan ke server terputus."),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _tampilkanDialogKonfirmasi() {
    String teksKonten = apakahOffline
        ? "Laporan Anda saat ini BARU TERSIMPAN DI HP dan belum terkirim ke pusat. Jika dihapus, data bencana ini akan hilang permanen. Apakah Anda yakin?"
        : "Apakah Anda yakin ingin menghapus laporan ini ?";
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(
                Icons.warning_amber_rounded, 
                color: apakahOffline ? Colors.orange.shade800 : Colors.amber, 
                size: 28
              ),
              const SizedBox(width: 10),
              const Text("Konfirmasi", style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          content: Text(
            teksKonten,
            style: const TextStyle(fontSize: 14, height: 1.4, color: Colors.black87),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Batal", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _hapusDanMulaiAwal();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryRed,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                elevation: 0,
              ),
              child: const Text("Ya, Hapus", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _hapusDanMulaiAwal() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); 
    if (mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil('/splash', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Status Laporan Anda", style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: const Color(0xFFF8F9FA),
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false, 
      ),
      body: RefreshIndicator(
        onRefresh: _ambilStatusTerbaru,
        color: primaryRed,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(), 
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(10),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(tipeBencana, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: apakahOffline ? Colors.orange.withAlpha(25) : Colors.green.withAlpha(25), 
                          borderRadius: BorderRadius.circular(20)
                        ),
                        child: Text(
                          apakahOffline ? "PENDING" : "TERKIRIM", 
                          style: TextStyle(fontSize: 10, color: apakahOffline ? Colors.orange.shade900 : Colors.green, fontWeight: FontWeight.bold)
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.location_on_rounded, size: 16, color: Colors.black45),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "Lokasi: $lokasiLengkap (Kec. $kecamatanBencana, $kotaKabupatenBencana)", 
                          style: const TextStyle(fontSize: 13, color: Colors.black54, height: 1.3)
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 20, thickness: 1),
                  Row(
                    children: [
                      const Icon(Icons.person_outline_rounded, size: 16, color: Colors.black45),
                      const SizedBox(width: 8),
                      Text("Pelapor: $namaPelapor", style: const TextStyle(fontSize: 13, color: Colors.black87)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.phone_android_rounded, size: 16, color: Colors.black45),
                      const SizedBox(width: 8),
                      Text("No. Telp: $nomorTelepon", style: const TextStyle(fontSize: 13, color: Colors.black87)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.access_time_filled_rounded, size: 16, color: Colors.black45),
                      const SizedBox(width: 8),
                      Text(
                        "Dikirim: $tanggalKirim | Jam $jamKirim WIB", 
                        style: const TextStyle(fontSize: 13, color: Colors.black87, fontWeight: FontWeight.w500)
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 25),
            const Text("Progres Validasi Laporan", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
            const SizedBox(height: 20),
            Column(
              children: [
                _buildTimelineStep(
                  stepIndex: 1,
                  title: "Laporan Terkirim",
                  subtitle: apakahOffline 
                      ? "Data tertahan di HP (Mode Offline). Menunggu koneksi internet aktif."
                      : "Data sukses terkirim dan masuk ke dalam antrean sistem pusat.",
                  waktuSukses: waktuDikirim != "-" ? waktuDikirim : null, 
                ),
                _buildTimelineStep(
                  stepIndex: 2,
                  title: "Laporan Diverifikasi",
                  subtitle: "Admin sedang meninjau validitas info & koordinat GPS melalui telepon konfirmasi.",
                  waktuSukses: waktuDivalidasi != "-" ? waktuDivalidasi : null, 
                ),
                _buildTimelineStep(
                  stepIndex: 3,
                  title: "Laporan Di-Publish",
                  subtitle: "Laporan dinyatakan valid dan sudah diterbitkan ke peta publik penanganan.",
                  waktuSukses: waktuDipublish != "-" ? waktuDipublish : null, 
                  isLast: true,
                ),
              ],
            ),

            const SizedBox(height: 30),

               Center(
                child: SizedBox(
                height: 38,
                child: OutlinedButton.icon(
                  onPressed: _tampilkanDialogKonfirmasi,
                  icon: Icon(Icons.delete_outline_rounded, size: 16, color: primaryRed),
                  label: Text(
                    "Hapus Laporan",
                    style: TextStyle(
                      color: primaryRed,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: primaryRed.withValues(alpha: 0.45), width: 1),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineStep({
    required int stepIndex,
    required String title,
    required String subtitle,
    String? waktuSukses, 
    bool isLast = false,
  }) {
    bool isCompleted = statusBencana > stepIndex || (isLast && statusBencana == 4);
    bool isActive = statusBencana == stepIndex && (!isLast || statusBencana != 4);    

    Color warnaKuningProses = Colors.amber.shade700;
    Color warnaGarisPenghubung = isCompleted ? Colors.green : Colors.grey.shade300;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            SizedBox(
              width: 45,
              height: 45,
              child: _pulseController == null
                  ? const Center(child: SizedBox(width: 26, height: 26))
                  : AnimatedBuilder(
                      animation: _pulseController!,
                      builder: (context, child) {
                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            if (isActive)
                              Container(
                                width: 24 + (_pulseController!.value * 16),
                                height: 24 + (_pulseController!.value * 16),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: warnaKuningProses.withAlpha((255 * (1.0 - _pulseController!.value)).toInt()),
                                ),
                              ),
                            Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: isCompleted 
                                    ? Colors.green 
                                    : (isActive ? warnaKuningProses : Colors.grey.shade300),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isCompleted ? Icons.check : (isActive ? Icons.radio_button_checked : Icons.circle),
                                size: 14,
                                color: isActive || isCompleted ? Colors.white : Colors.grey.shade400,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 50,
                color: warnaGarisPenghubung,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12), 
              Text(
                title,
                style: TextStyle(
                  fontSize: 14, 
                  fontWeight: FontWeight.bold, 
                  color: isCompleted ? Colors.green : (isActive ? warnaKuningProses : Colors.black38)
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12, 
                  color: isActive || isCompleted ? Colors.black54 : Colors.black38, 
                  height: 1.4
                ),
              ),
              if (waktuSukses != null) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.green.withAlpha(25),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.check_circle_outline_rounded, size: 12, color: Colors.green),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                "Selesai: $waktuSukses",
                                style: const TextStyle(
                                  fontSize: 11, 
                                  color: Colors.green, 
                                  fontWeight: FontWeight.bold
                                ),
                                softWrap: true,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
