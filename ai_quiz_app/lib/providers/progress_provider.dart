import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_providers.dart';

final userProgressProvider = StreamProvider<Map<String, double>>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return const Stream.empty();
  final docRef = FirebaseFirestore.instance.collection('user_progress').doc(uid);
  return docRef.snapshots().map((snap) {
    final data = snap.data() ?? <String, dynamic>{};
    return data.map((key, value) => MapEntry(key, (value as num).toDouble()));
  });
});