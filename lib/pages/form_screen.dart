import 'dart:async';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart'; 
import 'package:aplikasi_mobile_lapor_bencana/widgets/form_identitas.dart'; 
import 'package:aplikasi_mobile_lapor_bencana/widgets/form_kejadian.dart'; 
import 'package:aplikasi_mobile_lapor_bencana/widgets/form_lokasi.dart'; 
import 'package:aplikasi_mobile_lapor_bencana/widgets/form_dampak.dart'; 
import 'package:aplikasi_mobile_lapor_bencana/widgets/form_preview.dart';
import 'package:aplikasi_mobile_lapor_bencana/widgets/form_panduan.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:aplikasi_mobile_lapor_bencana/pages/status_laporan_screen.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:http/http.dart' as http;
import '/helpers/database_helper.dart';
import 'dart:convert';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class LaporFormScreen extends StatefulWidget {
  const LaporFormScreen({super.key});

  @override
  State<LaporFormScreen> createState() => _LaporFormScreenState();
}

class _LaporFormScreenState extends State<LaporFormScreen> {
  final PageController _pageController = PageController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _whatsappController = TextEditingController();
  final TextEditingController _waktuController = TextEditingController();
  String? _selectedBencana;
  final TextEditingController _alamatController = TextEditingController();
  String? _selectedProvinsi;
  String? _selectedKabupaten;
  String? _selectedKecamatan;
  String? _gpsKoordinat;
  XFile? _fotoSapi;
  bool _tampilkanPeringatanFoto = false;
  final TextEditingController _meninggalController = TextEditingController();
  final TextEditingController _lukaBeratController = TextEditingController();
  final TextEditingController _lukaRinganController = TextEditingController();
  final TextEditingController _rusakBeratRumahController = TextEditingController();
  final TextEditingController _rusakSedangRumahController = TextEditingController();
  final TextEditingController _rusakRinganRumahController = TextEditingController();
  final TextEditingController _rusakMasjidController = TextEditingController();
  final TextEditingController _rusakSekolahController = TextEditingController();
  final TextEditingController _rusakFaskesController = TextEditingController(); 
  final TextEditingController _rusakInfrastrukturController = TextEditingController();

  int _currentStep = 1;
  final int _totalSteps = 6; 
  final Color primaryRed = const Color.fromARGB(255, 167, 12, 12);
  bool _isDeviceOnline = true;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  String? _pesanNotifikasiAtas;
  Color _warnaNotifikasiAtas = const Color.fromARGB(255, 167, 12, 12);
  Timer? _notifTimer;
  double get _progressValue => _currentStep / _totalSteps;

  void _tampilkanNotifikasiAtas(
    String pesan, {
    Color warnaLatar = const Color.fromARGB(255, 167, 12, 12),
    Duration durasi = const Duration(seconds: 3),
  }) {
    _notifTimer?.cancel();
    if (!mounted) return;
    setState(() {
      _pesanNotifikasiAtas = pesan;
      _warnaNotifikasiAtas = warnaLatar;
    });
    _notifTimer = Timer(durasi, () {
      if (!mounted) return;
      setState(() {
        _pesanNotifikasiAtas = null;
      });
    });
  }

  @override
  void initState() {
    super.initState();
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> results) {
      bool adaKoneksiInternet = results.contains(ConnectivityResult.wifi) || 
                                results.contains(ConnectivityResult.mobile);
      if (mounted) {
        setState(() {
          _isDeviceOnline = adaKoneksiInternet;
        });
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _cekInternetDanAmbilLokasiOtomatis();
      }
    });
  }

    Future<void> _cekInternetDanAmbilLokasiOtomatis() async {
      var connectivityResult = await Connectivity().checkConnectivity();
      bool isOnline = connectivityResult.contains(ConnectivityResult.wifi) || 
                      connectivityResult.contains(ConnectivityResult.mobile);

      if (isOnline) {
        try {
          LocationPermission permission = await Geolocator.checkPermission();
          if (permission == LocationPermission.denied) {
            permission = await Geolocator.requestPermission();
          }

          Position position = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
          );
          
        if (!mounted) return;
        setState(() {
          _gpsKoordinat = "${position.latitude}, ${position.longitude}";
          });
          try {
            List<Placemark> placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
            if (placemarks.isNotEmpty) {
              Placemark tempat = placemarks[0];
              setState(() {
                _alamatController.text = "${tempat.street}, ${tempat.subLocality}, ${tempat.locality}";
              });
            }
          } catch (geocodingError) {
            debugPrint("Gagal mengambil nama jalan detail: $geocodingError");
          }

          if (!mounted) return;
          _tampilkanNotifikasiAtas(
            " Mode Online.",
            warnaLatar: const Color.fromARGB(255, 46, 125, 50), 
            durasi: const Duration(seconds: 4),
          );
        } catch (e) {
          debugPrint("Gagal autofill online pas baru masuk: $e");
        }
      } else {
        if (!mounted) return;
        _tampilkanNotifikasiAtas(
          "Mode Offline.",
          warnaLatar: const Color.fromARGB(255, 165, 11, 0), 
        );
      }
    }

  @override
  void dispose() {
    _notifTimer?.cancel();
    _connectivitySubscription?.cancel();
    _pageController.dispose();
    _nameController.dispose();
    _whatsappController.dispose();
    _waktuController.dispose();
    _alamatController.dispose(); 
    _meninggalController.dispose();
    _lukaBeratController.dispose();
    _lukaRinganController.dispose();
    _rusakBeratRumahController.dispose();
    _rusakSedangRumahController.dispose();
    _rusakRinganRumahController.dispose();
    _rusakMasjidController.dispose();
    _rusakSekolahController.dispose();
    _rusakFaskesController.dispose();
    _rusakInfrastrukturController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep == 4 && (_fotoSapi == null || _fotoSapi!.path.isEmpty)) {
      setState(() {
        _tampilkanPeringatanFoto = true;
      });
      _tampilkanNotifikasiAtas(
        "Foto bukti kejadian wajib diisi sebelum ke slide berikutnya.",
        warnaLatar: primaryRed,
      );
      return; 
    }

    if (_currentStep < _totalSteps) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() {
        _currentStep++;
      });
    } else {
      _showPersetujuanDialog();
    }
  }

  void _prevStep() {
    if (_currentStep > 1) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() {
        _currentStep--;
      });
    }
  }

  void _showPersetujuanDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.assignment_turned_in_rounded, color: primaryRed, size: 26),
              const SizedBox(width: 10),
              const Text(
                "Kirim Laporan", 
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 18),
              const Text(
                "Apakah Anda ingin melanjutkan pengiriman laporan ini?",
                style: TextStyle(fontSize: 13, color: Colors.black54, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          actionsPadding: const EdgeInsets.only(right: 15, bottom: 15),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Batal", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(); 
                _showSuccessDialog(); 
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryRed,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                elevation: 0,
              ),
              child: const Text("Setuju Kirim", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false, 
      builder: (BuildContext dialogContext) { 
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 15),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: Colors.green,
                  size: 60,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "Laporan Diproses!",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 10),
              const Text(
                "Data bencana telah berhasil diamankan ke dalam sistem aplikasi.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.black54, height: 1.4),
              ),
              const SizedBox(height: 25),
              
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  onPressed: () async {
                    if (_fotoSapi == null || _fotoSapi!.path.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("⚠️ Foto bukti bencana wajib diambil / dimasukkan!"),
                          backgroundColor: Colors.orange,
                        ),
                      );
                      return; 
                    }

                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (_) => const Center(child: CircularProgressIndicator(color: Colors.white)),
                    );
                    try {
                      final List<ConnectivityResult> connectivityResult = await (Connectivity().checkConnectivity());
                      bool isOffline = connectivityResult.contains(ConnectivityResult.none);

                      DateTime sekarang = DateTime.now();
                      String tanggal = "${sekarang.day}/${sekarang.month}/${sekarang.year}";
                      String menit = sekarang.minute < 10 ? "0${sekarang.minute}" : "${sekarang.minute}";
                      String jam = "${sekarang.hour}:$menit WIB";

                      Map<String, dynamic> dataSQLite = {
                        'nama_pelapor': _nameController.text.isNotEmpty ? _nameController.text : "Anonim",
                        'nomor_telepon': _whatsappController.text.isNotEmpty ? _whatsappController.text : "-",
                        'jenis_bencana': _selectedBencana ?? "Bencana Alam",
                        'tanggal_kirim': tanggal,
                        'jam_kirim': jam,
                        'lokasi': _alamatController.text.isNotEmpty ? _alamatController.text : "Wilayah Kejadian",
                        'provinsi': _selectedProvinsi ?? "-",
                        'kabupaten': _selectedKabupaten ?? "-",
                        'kecamatan': _selectedKecamatan ?? "-",
                        'gps_koordinat': _gpsKoordinat ?? "-",
                        'korban_meninggal': int.tryParse(_meninggalController.text) ?? 0,
                        'korban_luka_berat': int.tryParse(_lukaBeratController.text) ?? 0,
                        'korban_luka_ringan': int.tryParse(_lukaRinganController.text) ?? 0,
                        'rusak_berat_rumah': int.tryParse(_rusakBeratRumahController.text) ?? 0,
                        'rusak_sedang_rumah': int.tryParse(_rusakSedangRumahController.text) ?? 0,
                        'rusak_ringan_rumah': int.tryParse(_rusakRinganRumahController.text) ?? 0,
                        'rusak_rumah_ibadah': int.tryParse(_rusakMasjidController.text) ?? 0,
                        'rusak_sekolah': int.tryParse(_rusakSekolahController.text) ?? 0,
                        'rusak_faskes': int.tryParse(_rusakFaskesController.text) ?? 0,
                        'rusak_infrastruktur': int.tryParse(_rusakInfrastrukturController.text) ?? 0,
                        'foto': _fotoSapi!.path, 
                        'is_synced': 0, 
                      };

                      if (!isOffline) {
                        try {
                          String urlLaravel = "--------------------------------------------";
                          var request = http.MultipartRequest('POST', Uri.parse(urlLaravel));

                          request.fields['nama_pelapor'] = dataSQLite['nama_pelapor'];
                          request.fields['nomor_telepon'] = dataSQLite['nomor_telepon'];
                          request.fields['jenis_bencana'] = dataSQLite['jenis_bencana'];
                          request.fields['tanggal_kirim'] = dataSQLite['tanggal_kirim'];
                          request.fields['jam_kirim'] = dataSQLite['jam_kirim'];
                          request.fields['lokasi'] = dataSQLite['lokasi'];
                          request.fields['provinsi'] = dataSQLite['provinsi'];
                          request.fields['kabupaten'] = dataSQLite['kabupaten'];
                          request.fields['kecamatan'] = dataSQLite['kecamatan'];
                          request.fields['gps_koordinat'] = dataSQLite['gps_koordinat'];
                          request.fields['korban_meninggal'] = dataSQLite['korban_meninggal'].toString();
                          request.fields['korban_luka_berat'] = dataSQLite['korban_luka_berat'].toString();
                          request.fields['korban_luka_ringan'] = dataSQLite['korban_luka_ringan'].toString();
                          request.fields['rusak_berat_rumah'] = dataSQLite['rusak_berat_rumah'].toString();
                          request.fields['rusak_sedang_rumah'] = dataSQLite['rusak_sedang_rumah'].toString();
                          request.fields['rusak_ringan_rumah'] = dataSQLite['rusak_ringan_rumah'].toString();
                          request.fields['rusak_rumah_ibadah'] = dataSQLite['rusak_rumah_ibadah'].toString();
                          request.fields['rusak_sekolah'] = dataSQLite['rusak_sekolah'].toString();
                          request.fields['rusak_faskes'] = dataSQLite['rusak_faskes'].toString();
                          request.fields['rusak_infrastruktur'] = dataSQLite['rusak_infrastruktur'].toString();
                          request.fields['status'] = 'pending';

                          request.files.add(await http.MultipartFile.fromPath(
                            'foto', 
                            _fotoSapi!.path,
                          ));

                          var streamedResponse = await request.send().timeout(const Duration(seconds: 10));
                          var response = await http.Response.fromStream(streamedResponse);

                          if (response.statusCode == 201 || response.statusCode == 200) {
                            debugPrint("🔥 API SUKSES: Data & Foto berhasil masuk MySQL phpMyAdmin!");
                            dataSQLite['is_synced'] = 1; 

                            try {
                              final responData = json.decode(response.body);
                              if (responData['id'] != null) {
                                final prefs = await SharedPreferences.getInstance();
                                await prefs.setInt('idLaporanPusat', responData['id']);
                                debugPrint("🆔 ID LAPORAN PUSAT BERHASIL DISIMPAN DI HP: ${responData['id']}");
                              }
                            } catch (e) {
                              debugPrint("⚠️ Gagal membedah / menyimpan ID dari server: $e");
                            }
                          } else {
                            debugPrint("⚠️ SERVER MERESPON GA JELAS: ${response.statusCode}");
                          }
                        } catch (apiError) {
                          debugPrint("❌ GAGAL KONTAK BACKEND LARAVEL: Server down. Error: $apiError");
                        }
                      }

                      await DatabaseHelper.instance.insertLaporan(dataSQLite);
                      final prefs = await SharedPreferences.getInstance();
                      await prefs.setBool('sudahLapor', true);
                      await prefs.setString('tglLapor', tanggal);
                      await prefs.setString('jamLapor', jam);
                      await prefs.setString('jenisBencanaLapor', _selectedBencana ?? "Bencana Alam");
                      await prefs.setString('provinsiLapor', _selectedProvinsi ?? "-");
                      await prefs.setString('kotaLapor', _selectedKabupaten ?? "-");
                      await prefs.setString('kecamatanLapor', _selectedKecamatan ?? "-");
                      await prefs.setString('lokasiLapor', _alamatController.text.isNotEmpty ? _alamatController.text : "Wilayah Kejadian");
                      await prefs.setString('namaPelapor', _nameController.text.isNotEmpty ? _nameController.text : "Anonim");
                      await prefs.setString('noTelpPelapor', _whatsappController.text.isNotEmpty ? _whatsappController.text : "-");
                      await prefs.setBool('isOfflineStatus', isOffline);
                      await prefs.setString('fotoLapor', _fotoSapi!.path);
                      await prefs.reload();

                      if (dialogContext.mounted) {
                        Navigator.of(dialogContext).pop();
                        Navigator.of(dialogContext).pop();
                      }

                      if (mounted) {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (context) => const StatusLaporScreen()),
                        );
                      }

                    } catch (totalError) {
                      debugPrint("🚨 EROR TOTAL PADA DATABASE/PREFS: $totalError");
                      if (dialogContext.mounted) Navigator.of(dialogContext).pop();
                      
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Gagal mengamankan laporan: $totalError"), backgroundColor: Colors.red),
                        );
                      }
                    }
                  },
                  child: const Text(
                    "Selesai",
                    style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FA),
        elevation: 0,
        leading: _currentStep > 1
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black87),
                onPressed: _prevStep,
              )
            : null,
        
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20), 
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _isDeviceOnline ? Colors.green.withValues(alpha: 0.15) : Colors.red.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _isDeviceOnline ? Colors.green.withValues(alpha: 0.3) : Colors.red.withValues(alpha: 0.3),
                      width: 1
                    )
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _isDeviceOnline ? Colors.green : Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _isDeviceOnline ? "Online" : "Offline",
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: _isDeviceOnline ? Colors.green.shade800 : Colors.red.shade800,
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(width: 12),
                
                Text(
                  "Step $_currentStep of $_totalSteps",
                  style: const TextStyle(
                    color: Colors.black54, 
                    fontSize: 13, 
                    fontWeight: FontWeight.w600
                  ),
                ),
              ],
            ),
          )
        ],
      ),
      body: SafeArea(
        top: false,  
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: _progressValue, 
                  backgroundColor: Colors.grey.withValues(alpha: 0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(primaryRed),
                  minHeight: 8,
                ),
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: Stack(
                children: [
                  AnimatedPadding(
                    duration: const Duration(milliseconds: 200),
                    padding: EdgeInsets.only(top: _pesanNotifikasiAtas != null ? 54 : 0),
                    child: PageView(
                      controller: _pageController,
                      physics: const NeverScrollableScrollPhysics(), 
                      children: [
                        FormIdentitas(
                          nameController: _nameController,
                          whatsappController: _whatsappController,
                        ),
                        FormKejadian(
                          selectedBencana: _selectedBencana,
                          waktuController: _waktuController,
                          onBencanaChanged: (bencana) {
                            setState(() {
                              _selectedBencana = bencana;
                            });
                          },
                        ),
                        FormLokasi(
                          selectedProvinsi: _selectedProvinsi,
                          selectedKabupaten: _selectedKabupaten,
                          selectedKecamatan: _selectedKecamatan,
                          alamatController: _alamatController,
                          gpsKoordinat: _gpsKoordinat,
                          onProvinsiChanged: (val) {
                            setState(() {
                              _selectedProvinsi = val;
                              _selectedKabupaten = null; 
                              _selectedKecamatan = null; 
                            });
                          },
                          onKabupatenChanged: (val) {
                            setState(() {
                              _selectedKabupaten = val;
                              _selectedKecamatan = null; 
                            });
                          },
                          onKecamatanChanged: (val) {
                            setState(() {
                              _selectedKecamatan = val;
                            });
                          },
                          onGpsFetched: (val) {
                            setState(() {
                              _gpsKoordinat = val;
                            });
                          },
                        ),
                        FormDampak(
                          fotoSapi: _fotoSapi,
                          tampilkanPeringatanFoto: _tampilkanPeringatanFoto,
                          meninggalController: _meninggalController,
                          lukaBeratController: _lukaBeratController,
                          lukaRinganController: _lukaRinganController,
                          rusakBeratRumahController: _rusakBeratRumahController,
                          rusakSedangRumahController: _rusakSedangRumahController,
                          rusakRinganRumahController: _rusakRinganRumahController,
                          rusakMasjidController: _rusakMasjidController,
                          rusakSekolahController: _rusakSekolahController,
                          rusakFaskesController: _rusakFaskesController,
                          rusakInfrastrukturController: _rusakInfrastrukturController,
                          onFotoChanged: (foto) {
                            setState(() {
                              _fotoSapi = foto;
                              if (foto != null && foto.path.isNotEmpty) {
                                _tampilkanPeringatanFoto = false;
                              }
                            });
                          },
                        ),
                        FormPreview(
                          namaController: _nameController,
                          whatsappController: _whatsappController,
                          jenisBencana: _selectedBencana, 
                          waktuKejadian: _waktuController.text,
                          provinsi: _selectedProvinsi,
                          alamatController: _alamatController,
                          fotoSapi: _fotoSapi,
                          meninggalController: _meninggalController,
                          lukaBeratController: _lukaBeratController,
                          lukaRinganController: _lukaRinganController,
                          rusakBeratRumahController: _rusakBeratRumahController,
                          rusakSedangRumahController: _rusakSedangRumahController,
                          rusakRinganRumahController: _rusakRinganRumahController,
                          rusakMasjidController: _rusakMasjidController,
                          rusakSekolahController: _rusakSekolahController,
                          rusakFaskesController: _rusakFaskesController,
                          rusakInfrastrukturController: _rusakInfrastrukturController,
                        ),
                        const FormPanduan(), 
                      ],
                    ),
                  ),
                  if (_pesanNotifikasiAtas != null)
                    Positioned(
                      top: 0,
                      left: 30,
                      right: 30,
                      child: Material(
                        elevation: 4,
                        borderRadius: BorderRadius.circular(10),
                        color: _warnaNotifikasiAtas,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          child: Row(
                            children: [
                              const Icon(Icons.info_outline_rounded, color: Colors.white, size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _pesanNotifikasiAtas!,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.only(left: 30, right: 30, bottom: 25, top: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  _currentStep == _totalSteps
                      ? Expanded(
                          child: SizedBox(
                            height: 50,
                            child: ElevatedButton(
                              onPressed: _nextStep,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryRed,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12), 
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    "Kirim Laporan",
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 0.3),
                                  ),
                                  SizedBox(width: 10),
                                  Icon(Icons.send_rounded, size: 18),
                                ],
                              ),
                            ),
                          ),
                        )
                      : GestureDetector(
                          onTap: _nextStep,
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: const BoxDecoration(color: Colors.black87, shape: BoxShape.circle),
                            child: const Icon(Icons.arrow_forward, color: Colors.white, size: 26),
                          ),
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
