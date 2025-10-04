import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_model.dart';
import 'auth_providers.dart';

final userProvider = StreamProvider<AppUser?>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return const Stream.empty();
  final stream = FirebaseFirestore.instance.collection('users').doc(userId).snapshots().map((doc) {
    final data = doc.data();
    if (data == null) return null;
    return AppUser.fromMap(doc.id, data);
  });
  return stream;
});
