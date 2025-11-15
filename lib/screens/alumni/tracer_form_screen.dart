import 'package:flutter/material.dart';

class TracerFormScreen extends StatefulWidget {
  const TracerFormScreen({super.key});

  @override
  State<TracerFormScreen> createState() => _TracerFormScreenState();
}

class _TracerFormScreenState extends State<TracerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  String? nama,
      nim,
      tahunLulus,
      status,
      instansi,
      jabatan,
      universitas,
      prodi,
      alasan;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Form Tracer Alumni"),
        backgroundColor: const Color(0xFF00A6FF),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Informasi Pribadi",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              TextFormField(
                decoration: const InputDecoration(labelText: "Nama"),
                onSaved: (val) => nama = val,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: "NIM"),
                onSaved: (val) => nim = val,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: "Tahun Lulus"),
                onSaved: (val) => tahunLulus = val,
              ),
              const SizedBox(height: 20),

              const Text(
                "Status Alumni",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Column(
                children: [
                  RadioListTile(
                    title: const Text("Bekerja"),
                    value: "Bekerja",
                    groupValue: status,
                    onChanged: (val) => setState(() => status = val),
                  ),
                  RadioListTile(
                    title: const Text("Lanjut Studi"),
                    value: "Lanjut Studi",
                    groupValue: status,
                    onChanged: (val) => setState(() => status = val),
                  ),
                  RadioListTile(
                    title: const Text("Belum Bekerja"),
                    value: "Belum Bekerja",
                    groupValue: status,
                    onChanged: (val) => setState(() => status = val),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              if (status == "Bekerja") ...[
                const Text(
                  "Informasi Pekerjaan",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: "Instansi"),
                  onSaved: (val) => instansi = val,
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: "Jabatan"),
                  onSaved: (val) => jabatan = val,
                ),
              ] else if (status == "Lanjut Studi") ...[
                const Text(
                  "Informasi Studi",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: "Universitas"),
                  onSaved: (val) => universitas = val,
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: "Program Studi"),
                  onSaved: (val) => prodi = val,
                ),
              ] else if (status == "Belum Bekerja") ...[
                const Text(
                  "Informasi Tambahan",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: "Alasan Belum Bekerja",
                  ),
                  onSaved: (val) => alasan = val,
                ),
              ],

              const SizedBox(height: 30),
              Center(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00A6FF),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 30,
                      vertical: 12,
                    ),
                  ),
                  onPressed: () {
                    _formKey.currentState?.save();
                    Navigator.pop(context, {
                      'nama': nama ?? '-',
                      'nim': nim ?? '-',
                      'tahunLulus': tahunLulus ?? '-',
                      'status': status ?? '-',
                      'instansi': instansi ?? universitas ?? alasan ?? '-',
                      'tanggal': DateTime.now().toString().split(' ')[0],
                    });
                  },
                  child: const Text(
                    "Kirim",
                    style: TextStyle(color: Colors.white),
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
