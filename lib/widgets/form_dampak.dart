import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';

class FormDampak extends StatefulWidget {
  final XFile? fotoSapi; 
  final bool tampilkanPeringatanFoto; 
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

  final ValueChanged<XFile?> onFotoChanged;

  const FormDampak({
    super.key,
    required this.fotoSapi,
    this.tampilkanPeringatanFoto = false,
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
    required this.onFotoChanged,
    
  });

  @override
  State<FormDampak> createState() => _FormDampakState();
}

class _FormDampakState extends State<FormDampak> {
  bool _isCameraLoading = false;
  bool _peringatanKameraBatal = false; 
  Future<void> _bukaHalamanKamera() async {
    setState(() => _isCameraLoading = true);
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) throw 'Kamera tidak ditemukan pada perangkat ini.';

      if (!mounted) return;
      
      final XFile? hasilFoto = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => LayarKameraAktif(kameraTersedia: cameras.first),
        ),
      );

      if (hasilFoto != null) {
        setState(() => _peringatanKameraBatal = false); 
        widget.onFotoChanged(hasilFoto);
      } else if (widget.fotoSapi == null) { 
        setState(() => _peringatanKameraBatal = true); 
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Gagal membuka kamera: $e"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isCameraLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryRed = Color.fromARGB(255, 167, 12, 12);
    const Color whiteCardColor = Colors.white;
    final List<BoxShadow> cardShadow = [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.04),
        blurRadius: 12,
        offset: const Offset(0, 4),
      ),
    ];

    final bool tampilkanPeringatan = widget.fotoSapi == null && (widget.tampilkanPeringatanFoto || _peringatanKameraBatal); 

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Dampak & Bukti", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87)),
          const SizedBox(height: 8),
          const Text("Laporkan bukti foto bencana dan estimasi perkiraan dampak korban serta kerusakan.", style: TextStyle(fontSize: 14, color: Colors.black54)),
          const SizedBox(height: 25),
          _buildLabelField("Foto Bukti Kejadian"),
          GestureDetector(
            onTap: _isCameraLoading ? null : _bukaHalamanKamera,
            child: Container(
              width: double.infinity,
              height: 180,
              decoration: BoxDecoration(
                color: whiteCardColor, 
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: tampilkanPeringatan ? primaryRed : Colors.grey.shade300, 
                  width: tampilkanPeringatan ? 2.0 : 1.5, 
                ),
                boxShadow: cardShadow, 
                image: widget.fotoSapi != null
                    ? DecorationImage(
                        image: FileImage(File(widget.fotoSapi!.path)),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: widget.fotoSapi == null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _isCameraLoading
                            ? const CircularProgressIndicator(color: primaryRed)
                            : Icon(Icons.add_a_photo_outlined, size: 42, color: Colors.grey.shade600),
                        const SizedBox(height: 10),
                        Text(
                          "Upload Gambar",
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey.shade700),
                        ),
                      ],
                    )
                  : Container(
                      alignment: Alignment.bottomRight,
                      padding: const EdgeInsets.all(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.cached_rounded, color: Colors.white, size: 14),
                            SizedBox(width: 4),
                            Text("Ubah Foto", style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
            ),
          ),
          if (tampilkanPeringatan) ...[ 
            const SizedBox(height: 8),
            const Text(
              "Foto pada laporan wajib diisi.",
              style: TextStyle(color: primaryRed, fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ],
          const SizedBox(height: 25),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: whiteCardColor, 
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200, width: 1), 
              boxShadow: cardShadow, 
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.people_alt_rounded, size: 20, color: primaryRed),
                    SizedBox(width: 8),
                    Text("Estimasi Korban Jiwa", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87)),
                  ],
                ),
                const SizedBox(height: 16),
                _buildRowInputField("Meninggal Dunia", widget.meninggalController, primaryRed),
                const SizedBox(height: 14),
                _buildRowInputField("Luka Berat", widget.lukaBeratController, primaryRed),
                const SizedBox(height: 14),
                _buildRowInputField("Luka Ringan", widget.lukaRinganController, primaryRed),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: whiteCardColor, 
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200, width: 1), 
              boxShadow: cardShadow, 
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.home_work_rounded, size: 20, color: primaryRed),
                    SizedBox(width: 8),
                    Text("Estimasi Kerusakan Bangunan", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87)),
                  ],
                ),
                const SizedBox(height: 18),
                const Text("Rumah Tinggal Warga (Unit)", style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black54)),
                const SizedBox(height: 14),

                _buildRowInputField("Rumah Rusak Berat", widget.rusakBeratRumahController, primaryRed),
                const SizedBox(height: 12),
                _buildRowInputField("Rumah Rusak Sedang", widget.rusakSedangRumahController, primaryRed),
                const SizedBox(height: 12),
                _buildRowInputField("Rumah Rusak Ringan", widget.rusakRinganRumahController, primaryRed),

                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Divider(height: 1, thickness: 1),
                ),
                                
                const Text("Fasilitas Publik & Sosial (Unit)", style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black54)),
                const SizedBox(height: 14),
                
                _buildRowInputField("Tempat Ibadah", widget.rusakMasjidController, primaryRed), 
                const SizedBox(height: 12),
                _buildRowInputField("Gedung Sekolah", widget.rusakSekolahController, primaryRed),
                const SizedBox(height: 12),
                _buildRowInputField("Fasilitas Kesehatan ", widget.rusakFaskesController, primaryRed),
                const SizedBox(height: 12),
                _buildRowInputField("Infrastruktur (Jalan/Jembatan)", widget.rusakInfrastrukturController, primaryRed),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabelField(String label) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.black54)));
  Widget _buildRowInputField(String label, TextEditingController controller, Color primaryRed, {IconData? subIcon}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (subIcon != null) ...[
          Icon(subIcon, size: 18, color: Colors.black45),
          const SizedBox(width: 8),
        ],
        Expanded(
          flex: 3,
          child: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.black54)),
        ),
        const SizedBox(width: 15),
        Expanded(
          flex: 2,
          child: _buildNumericTextField(controller, "0", primaryRed),
        ),
      ],
    );
  }

  Widget _buildNumericTextField(TextEditingController controller, String hint, Color primaryRed) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      textAlign: TextAlign.center, 
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.black38, fontSize: 13),
        filled: true,
        fillColor: Colors.grey.shade50,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: primaryRed, width: 1.5)),
      ),
    );
  }
}

class LayarKameraAktif extends StatefulWidget {
  final CameraDescription kameraTersedia;
  const LayarKameraAktif({super.key, required this.kameraTersedia});

  @override
  State<LayarKameraAktif> createState() => _LayarKameraAktifState();
}

class _LayarKameraAktifState extends State<LayarKameraAktif> {
  late CameraController _cameraController;
  late Future<void> _inisialisasiControllerFuture;

  @override
  void initState() {
    super.initState();
    _cameraController = CameraController(
      widget.kameraTersedia,
      ResolutionPreset.high,
      enableAudio: false,
    );
    _inisialisasiControllerFuture = _cameraController.initialize();
  }

  @override
  void dispose() {
    _cameraController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: FutureBuilder<void>(
        future: _inisialisasiControllerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return Stack(
              children: [
                Center(child: CameraPreview(_cameraController)),
                Positioned(
                  top: 40,
                  left: 20,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                Positioned(
                  bottom: 40,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: GestureDetector(
                      onTap: () async {
                        try {
                          await _inisialisasiControllerFuture;
                          final XFile fotoHasilJepret = await _cameraController.takePicture();
                          if (!context.mounted) return;
                          Navigator.pop(context, fotoHasilJepret);
                        } catch (e) {
                          debugPrint("Gagal mengambil gambar: $e");
                        }
                      },
                      child: Container(
                        height: 76,
                        width: 76,
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        padding: const EdgeInsets.all(4),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.black, width: 3),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          } else {
            return const Center(child: CircularProgressIndicator(color: Colors.white));
          }
        },
      ),
    );
  }
}