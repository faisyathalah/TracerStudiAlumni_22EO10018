import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tracer_study/screens/shared/choose_login_screen.dart';

class DashboardAdmin extends StatefulWidget {
  const DashboardAdmin({super.key});

  @override
  State<DashboardAdmin> createState() => _DashboardAdminState();
}

class _DashboardAdminState extends State<DashboardAdmin> {
  int totalAlumni = 0;
  int bekerja = 0;
  int lanjutStudi = 0;
  int belumBekerja = 0;
  bool isLoading = true;

  List<QueryDocumentSnapshot> alumniTerbaru = [];

  @override
  void initState() {
    super.initState();
    _loadStatistik();
  }

  /// =====================
  /// LOAD DATA FIREBASE
  /// =====================
  Future<void> _loadStatistik() async {
    setState(() => isLoading = true);
    try {
      // Mengambil data dari koleksi 'alumni'
      // Diurutkan berdasarkan 'updatedAt' agar yang terbaru muncul di atas
      final snapshot =
          await FirebaseFirestore.instance
              .collection('alumni')
              .orderBy('updatedAt', descending: true)
              .get();

      int kerja = 0;
      int studi = 0;
      int belum = 0;

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final status = data['status']?.toString() ?? '';

        if (status == 'Bekerja') {
          kerja++;
        } else if (status == 'Lanjut Studi') {
          studi++;
        } else if (status == 'Belum Bekerja') {
          belum++;
        }
      }

      if (!mounted) return;

      setState(() {
        totalAlumni = snapshot.docs.length;
        bekerja = kerja;
        lanjutStudi = studi;
        belumBekerja = belum;
        // Mengambil 5 data alumni yang paling baru mengisi/update
        alumniTerbaru = snapshot.docs.take(5).toList();
        isLoading = false;
      });
    } catch (e) {
      debugPrint("Error fetching data: $e");
      if (mounted) setState(() => isLoading = false);
    }
  }

  /// =====================
  /// LOGOUT
  /// =====================
  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const ChooseLoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF00A6FF),
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    height: 40,
                    errorBuilder:
                        (context, error, stackTrace) =>
                            const Icon(Icons.school, color: Colors.white),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Tracer Study\nAlumni',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  PopupMenuButton(
                    icon: const Icon(Icons.more_vert, color: Colors.white),
                    onSelected: (value) {
                      if (value == 'logout') _logout(context);
                    },
                    itemBuilder:
                        (_) => const [
                          PopupMenuItem(
                            value: 'logout',
                            child: Row(
                              children: [
                                Icon(Icons.logout, color: Colors.red),
                                SizedBox(width: 8),
                                Text('Logout'),
                              ],
                            ),
                          ),
                        ],
                  ),
                ],
              ),
            ),

            // BODY (DASHBOARD)
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: RefreshIndicator(
                  onRefresh: _loadStatistik,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Dashboard Admin',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Kartu Statistik
                        Row(
                          children: [
                            _statCard(
                              'Total Alumni',
                              totalAlumni,
                              Icons.people,
                            ),
                            _statCard('Bekerja', bekerja, Icons.work),
                          ],
                        ),
                        Row(
                          children: [
                            _statCard(
                              'Lanjut Studi',
                              lanjutStudi,
                              Icons.school,
                            ),
                            _statCard(
                              'Belum Bekerja',
                              belumBekerja,
                              Icons.hourglass_empty,
                            ),
                          ],
                        ),

                        const SizedBox(height: 25),
                        const Text(
                          'Data Alumni Terbaru',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),

                        // List Alumni Terbaru
                        isLoading
                            ? const Center(child: CircularProgressIndicator())
                            : alumniTerbaru.isEmpty
                            ? const Center(
                              child: Padding(
                                padding: EdgeInsets.all(20),
                                child: Text(
                                  'Belum ada data di koleksi alumni',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ),
                            )
                            : Column(
                              children:
                                  alumniTerbaru.map((doc) {
                                    final data =
                                        doc.data() as Map<String, dynamic>;
                                    return ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      leading: const CircleAvatar(
                                        backgroundColor: Color(0xFF00A6FF),
                                        child: Icon(
                                          Icons.person,
                                          color: Colors.white,
                                        ),
                                      ),
                                      title: Text(
                                        data['nama'] ?? 'Tanpa Nama',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      subtitle: Text(
                                        'Lulus ${data['tahunLulus'] ?? '-'} • ${data['status'] ?? '-'}',
                                      ),
                                      trailing: SizedBox(
                                        width: 100,
                                        child: Text(
                                          data['instansi'] ??
                                              data['universitas'] ??
                                              '-',
                                          textAlign: TextAlign.right,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                            ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // FOOTER
            const Padding(
              padding: EdgeInsets.all(8),
              child: Text(
                'UNIVERSITAS NAHDLATUL ULAMA AL GHAZALI CILACAP',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 10),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String title, int count, IconData icon) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF00A6FF)),
            const SizedBox(height: 8),
            Text(
              count.toString(),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF00A6FF),
              ),
            ),
            Text(
              title,
              style: const TextStyle(fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
