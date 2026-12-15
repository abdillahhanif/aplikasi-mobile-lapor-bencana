import 'dart:async';
import 'dart:convert';
import 'dart:math'; 
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:geolocator/geolocator.dart';

class FormLokasi extends StatefulWidget {
  final String? selectedProvinsi;
  final String? selectedKabupaten;
  final String? selectedKecamatan;
  final TextEditingController alamatController;
  final String? gpsKoordinat;
  final ValueChanged<String?> onProvinsiChanged;
  final ValueChanged<String?> onKabupatenChanged;
  final ValueChanged<String?> onKecamatanChanged;
  final ValueChanged<String?> onGpsFetched;
  const FormLokasi({
    super.key,
    required this.selectedProvinsi,
    required this.selectedKabupaten,
    required this.selectedKecamatan,
    required this.alamatController,
    required this.gpsKoordinat,
    required this.onProvinsiChanged,
    required this.onKabupatenChanged,
    required this.onKecamatanChanged,
    required this.onGpsFetched,
  });

  @override
  State<FormLokasi> createState() => _FormLokasiState();
}

class _FormLokasiState extends State<FormLokasi> {
  bool _isLoadingGps = false;
  bool _isLoadingData = true; 

  List<dynamic> _rawWilayahData = []; 
  List<String> _listProvinsi = [];
  List<String> _listKabupaten = [];
  List<String> _listKecamatan = [];

  String? _pesanNotifikasiAtas;
  Color _warnaNotifikasiAtas = const Color.fromARGB(255, 167, 12, 12);
  Timer? _notifTimer;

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
    _muatDataWilayahDariJson(); 
  }

  @override
  void dispose() {
    _notifTimer?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant FormLokasi oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (widget.gpsKoordinat != null && widget.gpsKoordinat!.isNotEmpty) {
      if (widget.selectedProvinsi == null || widget.selectedProvinsi!.isEmpty || widget.selectedProvinsi == "") {
        Future.delayed(const Duration(milliseconds: 200), () {
          if (mounted && _rawWilayahData.isNotEmpty) {
            _ambilKoordinatGPSSekaligusWilayah();
          }
        });
      }
    }
  }

  Future<void> _muatDataWilayahDariJson() async {
    try {
      final String response = await rootBundle.loadString('assets/data/indonesia-region.min.json');
      final List<dynamic> data = await json.decode(response);
      
      setState(() {
        _rawWilayahData = data;
        _listProvinsi = _rawWilayahData.map<String>((item) => item['name'] as String).toList();
        _isLoadingData = false;
      });
      
      if (widget.selectedProvinsi != null) _updateListKabupaten(widget.selectedProvinsi!);
      if (widget.selectedProvinsi != null && widget.selectedKabupaten != null) {
        _updateListKecamatan(widget.selectedProvinsi!, widget.selectedKabupaten!);
      }
    } catch (e) {
      setState(() => _isLoadingData = false);
      debugPrint("Gagal memuat JSON wilayah: $e");
    }
  }

  void _updateListKabupaten(String namaProvinsi) {
    final provData = _rawWilayahData.firstWhere(
      (item) => item['name'] == namaProvinsi, 
      orElse: () => null
    );
    if (provData != null && provData['regencies'] != null) {
      setState(() {
        _listKabupaten = (provData['regencies'] as List<dynamic>)
            .map<String>((kab) => kab['name'] as String)
            .toList();
        _listKecamatan = []; 
      });
    }
  }

  void _updateListKecamatan(String namaProvinsi, String namaKabupaten) {
    final provData = _rawWilayahData.firstWhere(
      (item) => item['name'] == namaProvinsi, 
      orElse: () => null
    );
    if (provData != null && provData['regencies'] != null) {
      final regenciesList = provData['regencies'] as List<dynamic>;
      final kabData = regenciesList.firstWhere(
        (item) => item['name'] == namaKabupaten, 
        orElse: () => null
      );
      
      if (kabData != null && kabData['districts'] != null) {
        setState(() {
          _listKecamatan = (kabData['districts'] as List<dynamic>)
              .map<String>((dist) => dist['name'] as String)
              .toList();
        });
      }
    }
  }

  String _toTitleCase(String text) {
    if (text.isEmpty) return '';
    return text.split(' ').map((word) {
      if (word.isEmpty) return '';
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }

  double _hitungJarakAntaraDuaTitik(double lat1, double lon1, double lat2, double lon2) {
    var p = 0.017453292519943295; 
    var c = cos;
    var a = 0.5 - c((lat2 - lat1) * p)/2 + 
          c(lat1 * p) * c(lat2 * p) * (1 - c((lon2 - lon1) * p))/2;
    return 12742 * asin(sqrt(a)); 
  }

  Future<void> _ambilKoordinatGPSSekaligusWilayah() async {
    setState(() => _isLoadingGps = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) throw 'GPS di handphone Anda belum aktif.';

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) throw 'Izin lokasi ditolak.';
      }
      
      if (permission == LocationPermission.deniedForever) throw 'Izin lokasi ditolak permanen.';

      Position? position = await Geolocator.getLastKnownPosition();

      position ??= await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high, 
        ),
      ).timeout(
        const Duration(seconds: 12), 
        onTimeout: () => throw 'Pencarian satelit offline terlalu lama. Pastikan Anda di ruang terbuka.',
      );
      
      double userLat = position.latitude;
      double userLon = position.longitude;

      String? provinsiDitemukan;
      String? kabupatenDitemukan;
      String? kecamatanDitemukan;
      double jarakTerpendek = double.infinity;

      for (var prov in _rawWilayahData) {
        if (prov['regencies'] != null) {
          for (var kab in prov['regencies']) {
            if (kab['districts'] != null) {
              for (var kec in kab['districts']) {
                if (kec['latitude'] != null && kec['longitude'] != null) {
                  double latKec = double.tryParse(kec['latitude'].toString()) ?? 0.0;
                  double lonKec = double.tryParse(kec['longitude'].toString()) ?? 0.0;

                  double jarak = _hitungJarakAntaraDuaTitik(userLat, userLon, latKec, lonKec);
                  if (jarak < jarakTerpendek) {
                    jarakTerpendek = jarak;
                    provinsiDitemukan = prov['name'];
                    kabupatenDitemukan = kab['name'];
                    kecamatanDitemukan = kec['name'];
                  }
                }
              }
            }
          }
        }
      }

      String hasilKoordinat = "$userLat, $userLon";
      widget.onGpsFetched(hasilKoordinat);

      if (provinsiDitemukan != null && kabupatenDitemukan != null && kecamatanDitemukan != null) {
        widget.onProvinsiChanged(provinsiDitemukan);
        _updateListKabupaten(provinsiDitemukan);

        widget.onKabupatenChanged(kabupatenDitemukan);
        _updateListKecamatan(provinsiDitemukan, kabupatenDitemukan);

        widget.onKecamatanChanged(kecamatanDitemukan);

        String provClean = _toTitleCase(provinsiDitemukan);
        String kabClean = _toTitleCase(kabupatenDitemukan);
        String kecClean = _toTitleCase(kecamatanDitemukan);
        
        if (widget.alamatController.text.isEmpty || widget.alamatController.text.contains("Komplek/Jl.")) {
          widget.alamatController.text = "Komplek/Jl. [Isi Nama Jalan], Kecamatan $kecClean, $kabClean, Provinsi $provClean.";
        }
      }

      if (!mounted) return;
      _tampilkanNotifikasiAtas(
        "Wilayah Lokasi dapat Ditemukan!",
        warnaLatar: Colors.green,
      );

    } catch (e) {
      if (!mounted) return;
      _tampilkanNotifikasiAtas(
        "❌ Gagal: $e",
        warnaLatar: Colors.red,
      );
    } finally {
      if (mounted) setState(() => _isLoadingGps = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryRed = Color.fromARGB(255, 167, 12, 12);

    if (_isLoadingData) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: primaryRed),
            SizedBox(height: 14),
            Text("Memuat data wilayah Indonesia...", style: TextStyle(color: Colors.black54, fontSize: 14)),
          ],
        ),
      );
    }

    return Stack(
      children: [
        AnimatedPadding(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.only(top: _pesanNotifikasiAtas != null ? 54 : 0),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Lokasi Kejadian", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87)),
                const SizedBox(height: 8),
                const Text("Wajib klik tombol GPS merah di bawah terlebih dahulu untuk mengunci titik lokasi bencana (bisa Offline/Online), lalu lengkapi detail alamat secara manual jika Anda tidak ada internet.", style: TextStyle(fontSize: 14, color: Colors.black54)),
                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: _isLoadingGps ? null : _ambilKoordinatGPSSekaligusWilayah,
                    icon: _isLoadingGps 
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.gps_fixed, color: Colors.white, size: 18),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryRed,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    label: Text(
                      _isLoadingGps ? "Menghubungkan Satelit..." : "Dapatkan Lokasi GPS Saat Ini", 
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)
                    ),
                  ),
                ),
                
                const SizedBox(height: 10),
                const Divider(height: 30, thickness: 1, color: Colors.black12), 
                const SizedBox(height: 10),
                _buildLabelField("Provinsi"),
                DropdownButtonFormField<String>(
                  initialValue: widget.selectedProvinsi, 
                  dropdownColor: Colors.white,
                  isExpanded: true, 
                  hint: const Text("Pilih Provinsi", style: TextStyle(color: Colors.black38, fontSize: 14)),
                  decoration: _buildInputDecoration(), 
                  items: _listProvinsi.map((prov) => DropdownMenuItem(
                    value: prov, 
                    child: Text(
                      _toTitleCase(prov), 
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14),
                    ),
                  )).toList(),
                  onChanged: (newProv) {
                    widget.onProvinsiChanged(newProv);
                    widget.onKabupatenChanged(null);
                    widget.onKecamatanChanged(null);
                    if (newProv != null) _updateListKabupaten(newProv);
                  },
                ),
                const SizedBox(height: 20),
                _buildLabelField("Kabupaten / Kota"),
                DropdownButtonFormField<String>(
                  initialValue: widget.selectedKabupaten, 
                  dropdownColor: Colors.white,
                  isExpanded: true, 
                  disabledHint: const Text("Pilih provinsi dahulu", style: TextStyle(color: Colors.black26, fontSize: 14)),
                  hint: const Text("Pilih Kabupaten / Kota", style: TextStyle(color: Colors.black38, fontSize: 14)),
                  decoration: _buildInputDecoration(), 
                  items: _listKabupaten.isEmpty ? null : _listKabupaten.map((kab) => DropdownMenuItem(
                    value: kab, 
                    child: Text(
                      _toTitleCase(kab), 
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14),
                    ),
                  )).toList(),
                  onChanged: (newKab) {
                    widget.onKabupatenChanged(newKab);
                    widget.onKecamatanChanged(null);
                    if (widget.selectedProvinsi != null && newKab != null) {
                      _updateListKecamatan(widget.selectedProvinsi!, newKab);
                    }
                  },
                ),
                const SizedBox(height: 20),
                _buildLabelField("Kecamatan"),
                DropdownButtonFormField<String>(
                  initialValue: widget.selectedKecamatan, 
                  dropdownColor: Colors.white,
                  isExpanded: true, 
                  disabledHint: const Text("Pilih kabupaten dahulu", style: TextStyle(color: Colors.black26, fontSize: 14)),
                  hint: const Text("Pilih Kecamatan", style: TextStyle(color: Colors.black38, fontSize: 14)),
                  decoration: _buildInputDecoration(), 
                  items: _listKecamatan.isEmpty ? null : _listKecamatan.map((kec) => DropdownMenuItem(
                    value: kec, 
                    child: Text(
                      _toTitleCase(kec), 
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14),
                    ),
                  )).toList(),
                  onChanged: widget.onKecamatanChanged,
                ),
                const SizedBox(height: 20),
                _buildLabelField("Alamat Lengkap / Patokan"),
                TextFormField(
                  controller: widget.alamatController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: "Contoh: Jl. Ahmad Yani No. 12, dekat Menara Air...",
                    hintStyle: const TextStyle(color: Colors.black38, fontSize: 14),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: primaryRed, width: 1.5)),
                  ),
                ),
                
                const SizedBox(height: 25),
                if (widget.gpsKoordinat != null && widget.gpsKoordinat!.isNotEmpty) ...[
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade300, width: 0.5),
                      ),
                      child: Text(
                        "🔒 ID Lokasi (Lat, Long):\n${widget.gpsKoordinat!}",
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 11, 
                          color: Colors.black45, 
                          fontFamily: 'monospace',
                          height: 1.4,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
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
    );
  }

  Widget _buildLabelField(String label) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black87)));

  InputDecoration _buildInputDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color.fromARGB(255, 167, 12, 12), width: 1.5)),
    );
  }
}