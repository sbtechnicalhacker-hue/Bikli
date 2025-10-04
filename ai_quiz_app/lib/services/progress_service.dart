import 'package:cloud_firestore/cloud_firestore.dart';

class ProgressService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> updateProgress({
    required String userId,
    required String category,
    required int score,
    required int total,
  }) async {
    final docRef = _db.collection('user_progress').doc(userId);

    await _db.runTransaction((tx) async {
      final snap = await tx.get(docRef);
      final data = snap.data() ?? <String, dynamic>{};
      final current = (data[category] as num?)?.toDouble() ?? 0.0;
      // simple smoothing
      final newProgress = (current * 0.7) + ((score / total) * 100.0) * 0.3;
      tx.set(docRef, {category: newProgress}, SetOptions(merge: true));
    });
  }
}
