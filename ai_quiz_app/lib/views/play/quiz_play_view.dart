import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/question_model.dart';
import '../../services/sound_service.dart';
import '../../widgets/common_widgets.dart';

class QuizPlayView extends ConsumerStatefulWidget {
  const QuizPlayView({super.key});

  @override
  ConsumerState<QuizPlayView> createState() => _QuizPlayViewState();
}

class _QuizPlayViewState extends ConsumerState<QuizPlayView> {
  late List<Question> _questions;
  String _category = 'General Knowledge';
  int _index = 0;
  String? _selected;
  int _score = 0;
  Timer? _timer;
  int _remaining = 30;
  bool _showExplanation = false;
  final List<String> _userAnswers = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final extra = GoRouterState.of(context).extra;
    if (extra is Map) {
      _questions = (extra['questions'] as List<Question>?) ?? [];
      _category = (extra['category'] as String?) ?? _category;
    } else {
      _questions = (extra as List<Question>?) ?? [];
    }
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _remaining = 30;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remaining <= 0) {
        _onTimeUp();
      } else {
        setState(() => _remaining--);
      }
    });
  }

  void _onTimeUp() {
    _timer?.cancel();
    setState(() {
      _showExplanation = true;
    });
    Future.delayed(const Duration(seconds: 2), _nextQuestion);
  }

  Future<void> _select(String option) async {
    if (_showExplanation) return;
    setState(() => _selected = option);
    final isCorrect = option.trim() == _questions[_index].correctAnswer.trim();
    if (isCorrect) _score++;
    _userAnswers.add(option);
    await (isCorrect ? SoundService().playCorrect() : SoundService().playIncorrect());
    setState(() => _showExplanation = true);
    Future.delayed(const Duration(seconds: 2), _nextQuestion);
  }

  void _nextQuestion() {
    if (_index + 1 >= _questions.length) {
      if (context.mounted) context.go('/results', extra: {'score': _score, 'questions': _questions, 'answers': _userAnswers, 'category': _category});
      return;
    }
    setState(() {
      _index++;
      _selected = null;
      _showExplanation = false;
    });
    _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return const ResponsiveScaffold(body: Center(child: Text('No questions to play.')));
    }

    final q = _questions[_index];

    return ResponsiveScaffold(
      appBar: AppBar(
        title: Text('Question ${_index + 1}/${_questions.length}'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(value: (_index + 1) / _questions.length),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.timer),
              const SizedBox(width: 8),
              Text('$_remaining s'),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(q.question, style: Theme.of(context).textTheme.titleLarge),
            ),
          ),
          const SizedBox(height: 12),
          for (final option in q.options)
            Card(
              color: _showExplanation
                  ? (option == q.correctAnswer
                      ? Colors.green.withOpacity(0.2)
                      : (_selected == option ? Colors.red.withOpacity(0.2) : null))
                  : (_selected == option ? Theme.of(context).colorScheme.primaryContainer : null),
              child: ListTile(
                onTap: () => _select(option),
                title: Text(option),
              ),
            ),
          if (_showExplanation)
            Padding(
              padding: const EdgeInsets.only(top: 12.0),
              child: Text('Explanation: ${q.explanation}'),
            ),
        ],
      ),
    );
  }
}
