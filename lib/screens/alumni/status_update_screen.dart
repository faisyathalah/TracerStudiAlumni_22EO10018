import 'package:flutter/material.dart';

class StatusUpdateScreen extends StatefulWidget {
  const StatusUpdateScreen({super.key});

  @override
  State<StatusUpdateScreen> createState() => _StatusUpdateScreenState();
}

class _StatusUpdateScreenState extends State<StatusUpdateScreen> {
  String? selectedStatus;
  final TextEditingController instansiController = TextEditingController();
  final TextEditingController posisiController = TextEditingController();
  final TextEditingController tahunMulaiController = TextEditingController();
  final TextEditingController gajiController = TextEditingController();

  final List<String> statusOptions = [
    "Bekerja",
    "Lanjut Studi",
    "Wirausaha",
    "Belum Bekerja",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Perbarui Status Alumni"),
        backgroundColor: const Color(0xFF00A6FF),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Isi informasi terbaru Anda di bawah ini:",
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 16),

            // Dropdown Status
            DropdownButtonFormField<String>(
              value: selectedStatus,
              decoration: _inputDecoration("Status Saat Ini"),
              items:
                  statusOptions.map((status) {
                    return DropdownMenuItem(value: status, child: Text(status));
                  }).toList(),
              onChanged: (value) => setState(() => selectedStatus = value),
            ),
            const SizedBox(height: 12),

            // Input lainnya
            _buildTextField(instansiController, "Instansi / Universitas"),
            _buildTextField(posisiController, "Posisi / Jabatan"),
            _buildTextField(tahunMulaiController, "Tahun Mulai"),
            _buildTextField(gajiController, "Perkiraan Gaji"),

            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  // nanti disambung ke Firebase update
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.save),
                label: const Text("Simpan Perubahan"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00A6FF),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        decoration: _inputDecoration(label),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      labelText: hint,
      labelStyle: const TextStyle(color: Colors.black54),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF00A6FF), width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    );
  }
}
