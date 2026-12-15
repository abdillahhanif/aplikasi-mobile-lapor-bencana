import 'package:flutter/material.dart';

class FormKejadian extends StatefulWidget {
  final String? selectedBencana;
  final ValueChanged<String?> onBencanaChanged;
  final TextEditingController waktuController;

  const FormKejadian({
    super.key,
    required this.selectedBencana,
    required this.onBencanaChanged,
    required this.waktuController,
  });

  @override
  State<FormKejadian> createState() => _FormKejadianState();
}

class _FormKejadianState extends State<FormKejadian> {
  final List<Map<String, dynamic>> _listBencana = [
    {"nama": "Banjir", "icon": Icons.water_rounded},
    {"nama": "Tanah Longsor", "icon": Icons.landscape_rounded},
    {"nama": "Tsunami", "icon": Icons.waves_rounded},
    {"nama": "Gempa Bumi", "icon": Icons.gavel_rounded},
    {"nama": "Gunung Meletus", "icon": Icons.volcano_rounded},
    {"nama": "Kebakaran Hutan & Lahan", "icon": Icons.local_fire_department_rounded},
    {"nama": "Angin Puting Beliung", "icon": Icons.tornado_rounded},
    {"nama": "Kekeringan", "icon": Icons.wb_sunny_rounded},
    {"nama": "Lainnya", "icon": Icons.help_outline_rounded},
  ];

  Future<void> _pilihWaktu(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color.fromARGB(255, 167, 12, 12),
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      if (!context.mounted) return;
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.light(
                primary: Color.fromARGB(255, 167, 12, 12),
                onPrimary: Colors.white,
                onSurface: Colors.black87,
              ),
            ),
            child: child!,
          );
        },
      );

      if (pickedTime != null) {
        final String tanggalFormatted = "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
        final String waktuFormatted = "${pickedTime.hour.toString().padLeft(2, '0')}:${pickedTime.minute.toString().padLeft(2, '0')}";
        
        setState(() {
          widget.waktuController.text = "$tanggalFormatted - $waktuFormatted WIB";
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryRed = Color.fromARGB(255, 167, 12, 12);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Informasi Kejadian",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          const SizedBox(height: 8),
          const Text(
            "Pilih jenis bencana yang terjadi serta waktu perkiraan kejadian dengan seakurat mungkin.",
            style: TextStyle(fontSize: 14, color: Colors.black54, height: 1.4),
          ),
          const SizedBox(height: 30),
          const Text(
            "Jenis Bencana",
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black87),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: widget.selectedBencana,
            dropdownColor: Colors.white,
            hint: const Text(
              "Pilih jenis bencana",
              style: TextStyle(color: Colors.black38, fontSize: 14),
            ),
            icon: const Icon(Icons.arrow_drop_down_rounded, color: Colors.black45, size: 30),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: primaryRed, width: 1.5),
              ),
            ),
            items: _listBencana.map((Map<String, dynamic> bencana) {
              return DropdownMenuItem<String>(
                value: bencana["nama"],
                child: Row(
                  children: [
                    Icon(bencana["icon"], color: primaryRed, size: 22),
                    const SizedBox(width: 12),
                    Text(
                      bencana["nama"],
                      style: const TextStyle(color: Colors.black87, fontSize: 15),
                    ),
                  ],
                ),
              );
            }).toList(),
            onChanged: (value) {
              widget.onBencanaChanged(value);
            },
          ),

          const SizedBox(height: 20),
          const Text(
            "Waktu Kejadian Bencana",
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black87),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: widget.waktuController,
            readOnly: true,
            onTap: () => _pilihWaktu(context),
            decoration: InputDecoration(
              hintText: "Pilih tanggal & waktu kejadian",
              hintStyle: const TextStyle(color: Colors.black38, fontSize: 14),
              suffixIcon: const Icon(Icons.calendar_month_rounded, color: primaryRed),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: primaryRed, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}