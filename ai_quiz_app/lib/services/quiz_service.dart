import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/question_model.dart';
import '../models/quiz_result_model.dart';

class QuizService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> saveQuizResult(QuizResult result) async {
    await _db.collection('quiz_results').add(result.toMap());
  }

  Future<void> cacheQuestions(String cacheKey, List<Question> questions) async {
    final prefs = await SharedPreferences.getInstance();
    final serialized = json.encode(questions.map((q) => q.toMap()).toList());
    await prefs.setString('quiz_cache_$cacheKey', serialized);
  }

  Future<List<Question>?> getCachedQuestions(String cacheKey) async {
    final prefs = await SharedPreferences.getInstance();
    final serialized = prefs.getString('quiz_cache_$cacheKey');
    if (serialized == null) return null;
    final data = json.decode(serialized) as List<dynamic>;
    return data.map((e) => Question.fromMap(e as Map<String, dynamic>)).toList();
  }
}
