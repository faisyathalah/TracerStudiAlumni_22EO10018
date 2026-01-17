import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TracerFormScreen extends StatefulWidget {
  const TracerFormScreen({super.key});

  @override
  State<TracerFormScreen> createState() => _TracerFormScreenState();
}

class _TracerFormScreenState extends State<TracerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;

  String? nama,
      nim,
      tahunLulus,
      status,
      instansi,
      jabatan,
      universitas,
      prodi,
      alasan;

  Future<void> _submitTracer() async {
    if (!_formKey.currentState!.validate()) return;
    if (status == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Pilih status alumni dulu!")),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => _isSaving = true);
    _formKey.currentState?.save();

    try {
      // MENYIMPAN KE KOLEKSI 'alumni' (AGAR SAMA DENGAN DASHBOARD)
      await FirebaseFirestore.instance.collection('alumni').doc(user.uid).set({
        'uid': user.uid,
        'nama': nama,
        'nim': nim,
        'tahunLulus': tahunLulus,
        'status': status,
        // Logika agar dashboard hanya membaca satu field 'instansi'
        'instansi':
            (status == "Bekerja")
                ? instansi
                : (status == "Lanjut Studi" ? universitas : alasan),
        'jabatan': jabatan,
        'universitas': universitas,
        'prodi': prodi,
        'alasan': alasan,
        'tanggal':
            DateTime.now().toString().split(' ')[0], // Format: YYYY-MM-DD
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      Navigator.pop(context, true); // Mengirim 'true' agar dashboard refresh
    } catch (e) {
      debugPrint("Error save: $e");
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Form Tracer Study"),
        backgroundColor: const Color(0xFF00A6FF),
      ),
      body:
          _isSaving
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        decoration: const InputDecoration(
                          labelText: "Nama Lengkap",
                        ),
                        onSaved: (val) => nama = val,
                      ),
                      TextFormField(
                        decoration: const InputDecoration(labelText: "NIM"),
                        onSaved: (val) => nim = val,
                      ),
                      TextFormField(
                        decoration: const InputDecoration(
                          labelText: "Tahun Lulus",
                        ),
                        onSaved: (val) => tahunLulus = val,
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        "Status Alumni",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      RadioListTile(
                        title: const Text("Bekerja"),
                        value: "Bekerja",
                        groupValue: status,
                        onChanged: (v) => setState(() => status = v),
                      ),
                      RadioListTile(
                        title: const Text("Lanjut Studi"),
                        value: "Lanjut Studi",
                        groupValue: status,
                        onChanged: (v) => setState(() => status = v),
                      ),
                      RadioListTile(
                        title: const Text("Belum Bekerja"),
                        value: "Belum Bekerja",
                        groupValue: status,
                        onChanged: (v) => setState(() => status = v),
                      ),

                      if (status == "Bekerja") ...[
                        TextFormField(
                          decoration: const InputDecoration(
                            labelText: "Nama Perusahaan/Instansi",
                          ),
                          onSaved: (val) => instansi = val,
                        ),
                        TextFormField(
                          decoration: const InputDecoration(
                            labelText: "Jabatan",
                          ),
                          onSaved: (val) => jabatan = val,
                        ),
                      ],
                      if (status == "Lanjut Studi") ...[
                        TextFormField(
                          decoration: const InputDecoration(
                            labelText: "Nama Universitas",
                          ),
                          onSaved: (val) => universitas = val,
                        ),
                        TextFormField(
                          decoration: const InputDecoration(
                            labelText: "Program Studi",
                          ),
                          onSaved: (val) => prodi = val,
                        ),
                      ],
                      if (status == "Belum Bekerja") ...[
                        TextFormField(
                          decoration: const InputDecoration(
                            labelText: "Alasan (Opsional)",
                          ),
                          onSaved: (val) => alasan = val,
                        ),
                      ],
                      const SizedBox(height: 30),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00A6FF),
                            padding: const EdgeInsets.all(15),
                          ),
                          onPressed: _submitTracer,
                          child: const Text(
                            "KIRIM DATA",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
    );
  }
}
