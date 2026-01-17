import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AlumniListScreen extends StatelessWidget {
  const AlumniListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          Colors.grey[100], // Latar belakang abu muda agar kartu terlihat
      appBar: AppBar(
        title: const Text('Daftar Alumni'),
        backgroundColor: const Color(0xFF00A6FF),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        // 🔥 DISAMAKAN: Pastikan koleksi ini sama dengan tempat Anda menyimpan di form (tracer_study)
        stream:
            FirebaseFirestore.instance
                .collection('tracer_study')
                .orderBy(
                  'updatedAt',
                  descending: true,
                ) // Menampilkan data terbaru di atas
                .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Terjadi kesalahan saat memuat data'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('Belum ada data alumni'));
          }

          final alumniList = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 10),
            itemCount: alumniList.length,
            itemBuilder: (context, index) {
              final data = alumniList[index].data() as Map<String, dynamic>;

              return Card(
                elevation: 2,
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFF00A6FF).withOpacity(0.1),
                      child: const Icon(Icons.person, color: Color(0xFF00A6FF)),
                    ),
                    title: Text(
                      data['nama'] ?? '-',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('NIM: ${data['nim'] ?? '-'}'),
                          Text('Tahun Lulus: ${data['tahunLulus'] ?? '-'}'),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: _getStatusColor(
                                data['status'],
                              ).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              data['status'] ?? '-',
                              style: TextStyle(
                                color: _getStatusColor(data['status']),
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right,
                      color: Colors.grey,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // Fungsi pembantu untuk memberi warna berbeda pada tiap status
  Color _getStatusColor(String? status) {
    switch (status) {
      case 'Bekerja':
        return Colors.green;
      case 'Lanjut Studi':
        return Colors.blue;
      case 'Wirausaha':
        return Colors.purple;
      case 'Belum Bekerja':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
}
