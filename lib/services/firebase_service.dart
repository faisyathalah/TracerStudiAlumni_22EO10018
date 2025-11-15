// Dummy Firebase service (bisa diisi nanti saat sudah terhubung)
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/alumni_model.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<Alumni>> getAllAlumni() async {
    final snapshot = await _firestore.collection('alumni').get();
    return snapshot.docs.map((doc) => Alumni.fromJson(doc.data())).toList();
  }
}
