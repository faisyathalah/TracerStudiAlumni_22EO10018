import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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
  void dispose() {
    instansiController.dispose();
    posisiController.dispose();
    tahunMulaiController.dispose();
    gajiController.dispose();
    super.dispose();
  }

  Future<void> _saveStatus() async {
    if (selectedStatus == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan pilih status terlebih dahulu')),
      );
      return;
    }

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      // Tampilkan Loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      // Ambil data profil dari koleksi 'users'
      final userDoc =
          await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get();

      String namaAlumni =
          userDoc.data()?['name'] ??
          'Alumni'; // Sesuai field 'name' di register

      // 🔥 DISAMAKAN: Menggunakan koleksi 'alumni' agar sinkron dengan Dashboard
      await FirebaseFirestore.instance.collection('alumni').doc(user.uid).set({
        'uid': user.uid,
        'nama': namaAlumni,
        'status': selectedStatus,
        'instansi': instansiController.text.trim(),
        'posisi': posisiController.text.trim(),
        'tahunMulai': tahunMulaiController.text.trim(),
        'gaji': gajiController.text.trim(),
        'tanggal': DateTime.now().toString().split(' ')[0], // Untuk Dashboard
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (!mounted) return;

      // Tutup Loading & Kembali ke Dashboard
      Navigator.pop(context); // Tutup loading
      Navigator.pop(
        context,
        true,
      ); // Kembali ke dashboard dengan membawa sinyal refresh

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data berhasil diperbarui!')),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // Tutup loading
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menyimpan data: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Perbarui Status Alumni"),
        backgroundColor: const Color(0xFF00A6FF),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Isi informasi terbaru Anda di bawah ini:",
              style: TextStyle(color: Colors.black54, fontSize: 16),
            ),
            const SizedBox(height: 20),

            DropdownButtonFormField<String>(
              value: selectedStatus,
              decoration: _inputDecoration(
                "Status Saat Ini",
                Icons.assignment_ind,
              ),
              items:
                  statusOptions.map((status) {
                    return DropdownMenuItem(value: status, child: Text(status));
                  }).toList(),
              onChanged: (value) => setState(() => selectedStatus = value),
            ),
            const SizedBox(height: 16),

            _buildTextField(
              instansiController,
              "Instansi / Universitas",
              Icons.business,
            ),
            _buildTextField(
              posisiController,
              "Posisi / Jabatan",
              Icons.work_outline,
            ),
            _buildTextField(
              tahunMulaiController,
              "Tahun Mulai",
              Icons.calendar_today,
              TextInputType.number,
            ),
            _buildTextField(
              gajiController,
              "Perkiraan Gaji",
              Icons.money,
              TextInputType.number,
            ),

            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _saveStatus,
                icon: const Icon(Icons.check_circle),
                label: const Text("SIMPAN PERUBAHAN"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00A6FF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, [
    TextInputType type = TextInputType.text,
  ]) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        keyboardType: type,
        decoration: _inputDecoration(label, icon),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      prefixIcon: Icon(icon, color: const Color(0xFF00A6FF)),
      labelText: label,
      labelStyle: const TextStyle(color: Colors.black54),
      filled: true,
      fillColor: Colors.blue.shade50.withOpacity(0.3),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF00A6FF), width: 2),
      ),
    );
  }
}
