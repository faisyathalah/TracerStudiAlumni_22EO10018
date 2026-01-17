import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../shared/choose_login_screen.dart';
import 'tracer_form_screen.dart';

class DashboardAlumniScreen extends StatefulWidget {
  const DashboardAlumniScreen({super.key});

  @override
  State<DashboardAlumniScreen> createState() => _DashboardAlumniScreenState();
}

class _DashboardAlumniScreenState extends State<DashboardAlumniScreen> {
  // Inisialisasi default harus '-'
  String namaUser = '-';
  String tahunLulus = '-';
  String status = '-';
  String instansi = '-';
  String tanggal = '-';
  bool sudahMengisi = false;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _refreshAllData();
  }

  // Fungsi untuk mereset state dan mengambil data baru
  Future<void> _refreshAllData() async {
    setState(() => isLoading = true);
    await _loadUser();
    await _loadAlumniData();
    if (mounted) {
      setState(() => isLoading = false);
    }
  }

  Future<void> _loadUser() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final doc =
          await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get();

      if (doc.exists && mounted) {
        setState(() {
          namaUser = doc['name'] ?? '-';
        });
      }
    } catch (e) {
      debugPrint("Error load user: $e");
    }
  }

  Future<void> _loadAlumniData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      // Menggunakan Source.server agar tidak mengambil data lama dari Cache HP
      final doc = await FirebaseFirestore.instance
          .collection('alumni')
          .doc(user.uid)
          .get(const GetOptions(source: Source.serverAndCache));

      // VALIDASI KETAT: Jika dokumen tidak ada ATAU isinya kosong
      if (!doc.exists || doc.data() == null || (doc.data() as Map).isEmpty) {
        if (mounted) {
          setState(() {
            sudahMengisi = false;
            tahunLulus = '-';
            status = '-';
            instansi = '-';
            tanggal = '-';
          });
        }
        return;
      }

      final data = doc.data() as Map<String, dynamic>;

      // Cek apakah field utama (seperti nim atau tahunLulus) ada isinya
      // Jika field-field ini null, anggap belum mengisi
      if (data['tahunLulus'] == null && data['status'] == null) {
        if (mounted) {
          setState(() => sudahMengisi = false);
        }
        return;
      }

      if (mounted) {
        setState(() {
          tahunLulus = data['tahunLulus']?.toString() ?? '-';
          status = data['status'] ?? '-';
          instansi = data['instansi'] ?? '-';
          tanggal = data['tanggal'] ?? '-';
          sudahMengisi = true;
        });
      }
    } catch (e) {
      debugPrint("Error load alumni data: $e");
      if (mounted) setState(() => sudahMengisi = false);
    }
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const ChooseLoginScreen()),
      (_) => false,
    );
  }

  // Helper Widget untuk Kartu Info (Mencegah Overflow)
  Widget _infoCard(IconData icon, String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF00A6FF), size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: RefreshIndicator(
        // Tambahkan fitur tarik ke bawah untuk refresh data
        onRefresh: _refreshAllData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              // HEADER
              Container(
                padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
                decoration: const BoxDecoration(
                  color: Color(0xFF00A6FF),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hallo, $namaUser',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const Text(
                            'Selamat Datang di Tracer Alumni UNUGHA',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.logout, color: Colors.white),
                      onPressed: _logout,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // STATUS BOX
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white),
                ),
                child: Row(
                  children: [
                    Icon(
                      sudahMengisi ? Icons.check_circle : Icons.error_outline,
                      color: sudahMengisi ? Colors.green : Colors.orange,
                      size: 35,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            sudahMengisi ? 'Sudah Mengisi' : 'Belum Mengisi',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            sudahMengisi
                                ? 'Data sudah tersimpan'
                                : 'Mohon lengkapi data Anda',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00A6FF),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const TracerFormScreen(),
                          ),
                        );
                        if (result == true) _refreshAllData();
                      },
                      child: Text(
                        sudahMengisi ? 'Edit' : 'Isi',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // RINGKASAN PRIBADI
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ringkasan Pribadi',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 15),
                    _infoCard(Icons.school, 'Tahun Lulus', tahunLulus),
                    _infoCard(Icons.work, 'Status Saat Ini', status),
                    _infoCard(Icons.business, 'Instansi', instansi),
                    _infoCard(Icons.event_available, 'Tanggal Update', tanggal),
                  ],
                ),
              ),

              const SizedBox(height: 40),
              const Text(
                'UNIVERSITAS NAHDLATUL ULAMA AL GHAZALI',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
