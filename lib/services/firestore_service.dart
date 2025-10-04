import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/quiz_model.dart';
import '../models/quiz_result_model.dart';

/// Firestore service for managing quiz data and user progress
class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Save quiz result to Firestore
  Future<void> saveQuizResult(QuizResultModel result) async {
    try {
      await _firestore.collection('quiz_results').add(result.toMap());
      
      // Update user statistics
      await _updateUserStatistics(result.userId, result);
      
      // Update category progress
      await _updateCategoryProgress(
        result.userId,
        result.category,
        result.percentageScore,
      );
    } catch (e) {
      throw Exception('Error saving quiz result: $e');
    }
  }

  /// Get user's quiz results
  Future<List<QuizResultModel>> getUserQuizResults(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection('quiz_results')
          .where('userId', isEqualTo: userId)
          .orderBy('timestamp', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => QuizResultModel.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      throw Exception('Error fetching quiz results: $e');
    }
  }

  /// Get user progress for all categories
  Future<Map<String, dynamic>> getUserProgress(String userId) async {
    try {
      final doc = await _firestore
          .collection('user_progress')
          .doc(userId)
          .get();

      if (doc.exists) {
        return doc.data() ?? {};
      }
      return {};
    } catch (e) {
      throw Exception('Error fetching user progress: $e');
    }
  }

  /// Update category progress
  Future<void> _updateCategoryProgress(
    String userId,
    String category,
    double score,
  ) async {
    try {
      final docRef = _firestore.collection('user_progress').doc(userId);
      final doc = await docRef.get();

      if (doc.exists) {
        final data = doc.data() ?? {};
        final categories = Map<String, dynamic>.from(data['categories'] ?? {});
        
        // Update category progress (average of all attempts)
        final currentProgress = categories[category] ?? 0.0;
        final newProgress = (currentProgress + score) / 2;
        categories[category] = newProgress;

        await docRef.update({
          'categories': categories,
          'lastUpdated': DateTime.now().toIso8601String(),
        });
      }
    } catch (e) {
      throw Exception('Error updating category progress: $e');
    }
  }

  /// Update user statistics after quiz completion
  Future<void> _updateUserStatistics(
    String userId,
    QuizResultModel result,
  ) async {
    try {
      final userRef = _firestore.collection('users').doc(userId);
      final userDoc = await userRef.get();

      if (userDoc.exists) {
        final data = userDoc.data() ?? {};
        final stats = Map<String, dynamic>.from(data['statistics'] ?? {});

        final totalQuizzes = (stats['totalQuizzes'] ?? 0) + 1;
        final currentAvg = stats['averageScore'] ?? 0.0;
        final newAvg = ((currentAvg * (totalQuizzes - 1)) + result.percentageScore) / totalQuizzes;

        // Determine best category
        final categoryScores = Map<String, double>.from(stats['categoryScores'] ?? {});
        categoryScores[result.category] = 
            ((categoryScores[result.category] ?? 0.0) + result.percentageScore) / 2;
        
        final bestCategory = categoryScores.entries
            .reduce((a, b) => a.value > b.value ? a : b)
            .key;

        await userRef.update({
          'statistics': {
            'totalQuizzes': totalQuizzes,
            'averageScore': newAvg,
            'bestCategory': bestCategory,
            'categoryScores': categoryScores,
            'lastQuizDate': DateTime.now().toIso8601String(),
          }
        });
      }
    } catch (e) {
      throw Exception('Error updating user statistics: $e');
    }
  }

  /// Get quiz statistics for charts
  Future<List<Map<String, dynamic>>> getQuizStatisticsOverTime(
    String userId,
    {int days = 30}
  ) async {
    try {
      final DateTime startDate = DateTime.now().subtract(Duration(days: days));
      
      final querySnapshot = await _firestore
          .collection('quiz_results')
          .where('userId', isEqualTo: userId)
          .where('timestamp', isGreaterThanOrEqualTo: startDate.toIso8601String())
          .orderBy('timestamp', descending: false)
          .get();

      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'date': DateTime.parse(data['timestamp']),
          'score': data['percentageScore'],
          'category': data['category'],
        };
      }).toList();
    } catch (e) {
      throw Exception('Error fetching quiz statistics: $e');
    }
  }

  /// Cache quiz for offline use
  Future<void> cacheQuiz(String userId, QuizModel quiz) async {
    try {
      await _firestore
          .collection('cached_quizzes')
          .doc('${userId}_${quiz.id}')
          .set(quiz.toMap());
    } catch (e) {
      throw Exception('Error caching quiz: $e');
    }
  }

  /// Get cached quizzes
  Future<List<QuizModel>> getCachedQuizzes(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection('cached_quizzes')
          .where(FieldPath.documentId, isGreaterThanOrEqualTo: userId)
          .where(FieldPath.documentId, isLessThan: '${userId}_\uf8ff')
          .get();

      return querySnapshot.docs
          .map((doc) => QuizModel.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      throw Exception('Error fetching cached quizzes: $e');
    }
  }
}
