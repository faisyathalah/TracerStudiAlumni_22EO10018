import 'package:flutter/material.dart';
import '../auth/login_screen.dart'; // pastikan path ini benar sesuai struktur project kamu
import 'tracer_form_screen.dart';

class DashboardAlumniScreen extends StatefulWidget {
  const DashboardAlumniScreen({super.key});

  @override
  State<DashboardAlumniScreen> createState() => _DashboardAlumniScreenState();
}

class _DashboardAlumniScreenState extends State<DashboardAlumniScreen> {
  String tahunLulus = '-';
  String status = '-';
  String instansi = '-';
  String tanggal = '-';
  bool sudahMengisi = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 🔹 Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color(0xFF00A6FF),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Teks sambutan
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hallo, Faisya Rizky Athalah',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Selamat Datang di Tracer Alumni UNUGHA',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),

                  // 🔹 Tombol Logout
                  IconButton(
                    icon: const Icon(Icons.logout, color: Colors.white),
                    tooltip: 'Keluar',
                    onPressed: () {
                      // Navigasi kembali ke halaman login
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 🔹 Status Box
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    sudahMengisi ? Icons.check_circle : Icons.warning_amber,
                    color: sudahMengisi ? Colors.green : Colors.orange,
                    size: 28,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sudahMengisi ? 'Sudah Mengisi' : 'Belum Mengisi',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: sudahMengisi ? Colors.green : Colors.orange,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          sudahMengisi
                              ? 'Terima kasih, data tracer kamu sudah tersimpan'
                              : 'Kamu belum mengisi tracer study. Yuk isi sekarang!',
                          style: const TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const TracerFormScreen(),
                        ),
                      );

                      if (result != null && result is Map<String, dynamic>) {
                        setState(() {
                          tahunLulus = result['tahunLulus'] ?? '-';
                          status = result['status'] ?? '-';
                          instansi = result['instansi'] ?? '-';
                          tanggal = result['tanggal'] ?? '-';
                          sudahMengisi = true;
                        });
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00A6FF),
                    ),
                    child: Text(
                      sudahMengisi ? 'Edit Data' : 'Isi Sekarang',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // 🔹 Ringkasan Pribadi
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Ringkasan Pribadi",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 15),
                  _buildInfoCard(Icons.school, "Tahun Lulus", tahunLulus),
                  _buildInfoCard(Icons.work, "Status Saat Ini", status),
                  _buildInfoCard(
                    Icons.business,
                    "Instansi / Universitas",
                    instansi,
                  ),
                  _buildInfoCard(
                    Icons.calendar_today,
                    "Tanggal Pengisian",
                    tanggal,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),
            const Text(
              "UNIVERSITAS NAHDLATUL ULAMA AL GHAZALI CILACAP",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(IconData icon, String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 5,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF00A6FF), size: 28),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
