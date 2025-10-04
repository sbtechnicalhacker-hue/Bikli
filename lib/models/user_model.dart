import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final DateTime createdAt;
  final Map<String, double> categoryProgress;
  final int totalQuizzesTaken;
  final double averageScore;
  final String? profileImageUrl;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.createdAt,
    this.categoryProgress = const {},
    this.totalQuizzesTaken = 0,
    this.averageScore = 0.0,
    this.profileImageUrl,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      categoryProgress: Map<String, double>.from(data['categoryProgress'] ?? {}),
      totalQuizzesTaken: data['totalQuizzesTaken'] ?? 0,
      averageScore: (data['averageScore'] ?? 0.0).toDouble(),
      profileImageUrl: data['profileImageUrl'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'createdAt': Timestamp.fromDate(createdAt),
      'categoryProgress': categoryProgress,
      'totalQuizzesTaken': totalQuizzesTaken,
      'averageScore': averageScore,
      'profileImageUrl': profileImageUrl,
    };
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    DateTime? createdAt,
    Map<String, double>? categoryProgress,
    int? totalQuizzesTaken,
    double? averageScore,
    String? profileImageUrl,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      createdAt: createdAt ?? this.createdAt,
      categoryProgress: categoryProgress ?? this.categoryProgress,
      totalQuizzesTaken: totalQuizzesTaken ?? this.totalQuizzesTaken,
      averageScore: averageScore ?? this.averageScore,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}