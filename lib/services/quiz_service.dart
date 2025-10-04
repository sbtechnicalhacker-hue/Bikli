import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/quiz_model.dart';
import '../models/quiz_result_model.dart';
import '../models/question_model.dart';

class QuizService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Save a quiz to Firestore
  Future<String> saveQuiz(QuizModel quiz) async {
    try {
      final docRef = await _firestore.collection('quizzes').add(quiz.toFirestore());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to save quiz: $e');
    }
  }

  /// Get a quiz by ID
  Future<QuizModel?> getQuiz(String quizId) async {
    try {
      final doc = await _firestore.collection('quizzes').doc(quizId).get();
      if (doc.exists) {
        return QuizModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get quiz: $e');
    }
  }

  /// Get quizzes by category
  Future<List<QuizModel>> getQuizzesByCategory(QuizCategory category) async {
    try {
      final query = await _firestore
          .collection('quizzes')
          .where('category', isEqualTo: category.name)
          .orderBy('createdAt', descending: true)
          .limit(20)
          .get();

      return query.docs.map((doc) => QuizModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get quizzes by category: $e');
    }
  }

  /// Save quiz result
  Future<String> saveQuizResult(QuizResultModel result) async {
    try {
      final docRef = await _firestore
          .collection('quiz_results')
          .add(result.toFirestore());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to save quiz result: $e');
    }
  }

  /// Get user's quiz results
  Future<List<QuizResultModel>> getUserQuizResults(String userId) async {
    try {
      final query = await _firestore
          .collection('quiz_results')
          .where('userId', isEqualTo: userId)
          .orderBy('completedAt', descending: true)
          .get();

      return query.docs
          .map((doc) => QuizResultModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get user quiz results: $e');
    }
  }

  /// Get user's quiz results by category
  Future<List<QuizResultModel>> getUserQuizResultsByCategory({
    required String userId,
    required QuizCategory category,
  }) async {
    try {
      final query = await _firestore
          .collection('quiz_results')
          .where('userId', isEqualTo: userId)
          .where('category', isEqualTo: category.name)
          .orderBy('completedAt', descending: true)
          .get();

      return query.docs
          .map((doc) => QuizResultModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get user quiz results by category: $e');
    }
  }

  /// Get user's best score for a category
  Future<double> getUserBestScore({
    required String userId,
    required QuizCategory category,
  }) async {
    try {
      final query = await _firestore
          .collection('quiz_results')
          .where('userId', isEqualTo: userId)
          .where('category', isEqualTo: category.name)
          .orderBy('percentage', descending: true)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        final result = QuizResultModel.fromFirestore(query.docs.first);
        return result.percentage;
      }
      return 0.0;
    } catch (e) {
      throw Exception('Failed to get user best score: $e');
    }
  }

  /// Get user's statistics
  Future<Map<String, dynamic>> getUserStatistics(String userId) async {
    try {
      final results = await getUserQuizResults(userId);
      
      if (results.isEmpty) {
        return {
          'totalQuizzes': 0,
          'averageScore': 0.0,
          'bestCategory': 'None',
          'totalTimeSpent': Duration.zero,
          'categoryStats': <String, Map<String, dynamic>>{},
        };
      }

      // Calculate overall statistics
      final totalQuizzes = results.length;
      final averageScore = results.fold<double>(
        0.0,
        (sum, result) => sum + result.percentage,
      ) / totalQuizzes;

      final totalTimeSpent = results.fold<Duration>(
        Duration.zero,
        (sum, result) => sum + result.timeTaken,
      );

      // Calculate category statistics
      final categoryStats = <String, Map<String, dynamic>>{};
      for (final category in QuizCategory.values) {
        final categoryResults = results
            .where((result) => result.category == category)
            .toList();
        
        if (categoryResults.isNotEmpty) {
          final categoryAverage = categoryResults.fold<double>(
            0.0,
            (sum, result) => sum + result.percentage,
          ) / categoryResults.length;
          
          final bestScore = categoryResults
              .map((result) => result.percentage)
              .reduce((a, b) => a > b ? a : b);
          
          categoryStats[category.name] = {
            'count': categoryResults.length,
            'average': categoryAverage,
            'bestScore': bestScore,
          };
        }
      }

      // Find best category
      String bestCategory = 'None';
      double bestCategoryScore = 0.0;
      categoryStats.forEach((category, stats) {
        if (stats['average'] > bestCategoryScore) {
          bestCategoryScore = stats['average'];
          bestCategory = category;
        }
      });

      return {
        'totalQuizzes': totalQuizzes,
        'averageScore': averageScore,
        'bestCategory': bestCategory,
        'totalTimeSpent': totalTimeSpent,
        'categoryStats': categoryStats,
      };
    } catch (e) {
      throw Exception('Failed to get user statistics: $e');
    }
  }

  /// Get recent quiz results for progress tracking
  Future<List<QuizResultModel>> getRecentQuizResults({
    required String userId,
    int limit = 10,
  }) async {
    try {
      final query = await _firestore
          .collection('quiz_results')
          .where('userId', isEqualTo: userId)
          .orderBy('completedAt', descending: true)
          .limit(limit)
          .get();

      return query.docs
          .map((doc) => QuizResultModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get recent quiz results: $e');
    }
  }

  /// Delete a quiz result
  Future<void> deleteQuizResult(String resultId) async {
    try {
      await _firestore.collection('quiz_results').doc(resultId).delete();
    } catch (e) {
      throw Exception('Failed to delete quiz result: $e');
    }
  }

  /// Update quiz result
  Future<void> updateQuizResult(QuizResultModel result) async {
    try {
      await _firestore
          .collection('quiz_results')
          .doc(result.id)
          .update(result.toFirestore());
    } catch (e) {
      throw Exception('Failed to update quiz result: $e');
    }
  }

  /// Get leaderboard for a category
  Future<List<QuizResultModel>> getCategoryLeaderboard({
    required QuizCategory category,
    int limit = 10,
  }) async {
    try {
      final query = await _firestore
          .collection('quiz_results')
          .where('category', isEqualTo: category.name)
          .orderBy('percentage', descending: true)
          .orderBy('timeTakenSeconds', descending: false)
          .limit(limit)
          .get();

      return query.docs
          .map((doc) => QuizResultModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get category leaderboard: $e');
    }
  }
}