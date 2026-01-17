import 'package:cloud_firestore/cloud_firestore.dart';

class AlumniModel {
  final String uid;
  final String nama;
  final String nim;
  final String jurusan;
  final int tahunLulus;
  final String status;
  final String email;
  final String noHp;
  final Timestamp? createdAt;

  AlumniModel({
    required this.uid,
    required this.nama,
    required this.nim,
    required this.jurusan,
    required this.tahunLulus,
    required this.status,
    required this.email,
    required this.noHp,
    this.createdAt,
  });

  factory AlumniModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AlumniModel(
      uid: data['uid'],
      nama: data['nama'],
      nim: data['npm'],
      jurusan: data['jurusan'],
      tahunLulus: data['tahunLulus'],
      status: data['status'],
      email: data['email'],
      noHp: data['noHp'],
      createdAt: data['createdAt'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'nama': nama,
      'nim': nim,
      'jurusan': jurusan,
      'tahunLulus': tahunLulus,
      'status': status,
      'email': email,
      'noHp': noHp,
      'createdAt': createdAt,
    };
  }
}
