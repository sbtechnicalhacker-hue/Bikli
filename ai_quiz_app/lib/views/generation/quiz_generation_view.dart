import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/quiz_providers.dart';
import '../../widgets/common_widgets.dart';

class QuizGenerationView extends ConsumerStatefulWidget {
  const QuizGenerationView({super.key});

  @override
  ConsumerState<QuizGenerationView> createState() => _QuizGenerationViewState();
}

class _QuizGenerationViewState extends ConsumerState<QuizGenerationView> {
  final _formKey = GlobalKey<FormState>();
  String _category = 'General Knowledge';
  String _difficulty = 'Easy';
  final _topic = TextEditingController();
  double _count = 10;

  @override
  void dispose() {
    _topic.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    if (!_formKey.currentState!.validate()) return;
    await ref.read(quizGenerationProvider.notifier).generate(
          category: _category,
          topic: _topic.text.trim(),
          difficulty: _difficulty,
          count: _count.toInt(),
        );
    if (!mounted) return;
    final state = ref.read(quizGenerationProvider);
    if (state.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Generation failed: ${state.error}')));
    } else if (state.questions.isNotEmpty) {
      context.go('/play', extra: {
        'questions': state.questions,
        'category': _category,
        'difficulty': _difficulty,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final genState = ref.watch(quizGenerationProvider);
    final isLoading = genState.isLoading;

    return ResponsiveScaffold(
      appBar: AppBar(title: const Text('Generate Quiz')),
      body: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: _category,
              items: const [
                DropdownMenuItem(value: 'Mathematics', child: Text('Mathematics')),
                DropdownMenuItem(value: 'Science', child: Text('Science')),
                DropdownMenuItem(value: 'History', child: Text('History')),
                DropdownMenuItem(value: 'Geography', child: Text('Geography')),
                DropdownMenuItem(value: 'General Knowledge', child: Text('General Knowledge')),
                DropdownMenuItem(value: 'Custom Category', child: Text('Custom Category')),
              ],
              onChanged: (v) => setState(() => _category = v ?? _category),
              decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _difficulty,
              items: const [
                DropdownMenuItem(value: 'Easy', child: Text('Easy')),
                DropdownMenuItem(value: 'Medium', child: Text('Medium')),
                DropdownMenuItem(value: 'Hard', child: Text('Hard')),
              ],
              onChanged: (v) => setState(() => _difficulty = v ?? _difficulty),
              decoration: const InputDecoration(labelText: 'Difficulty', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            LabeledTextField(label: 'Custom Topic (optional)', controller: _topic),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('Number of Questions'),
                Expanded(
                  child: Slider(
                    min: 5,
                    max: 20,
                    divisions: 15,
                    value: _count,
                    label: _count.round().toString(),
                    onChanged: (v) => setState(() => _count = v),
                  ),
                ),
                Text(_count.round().toString()),
              ],
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: PrimaryButton(label: 'Generate Quiz', onPressed: isLoading ? () {} : _generate, loading: isLoading),
            ),
            if (genState.error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12.0),
                child: Text('Error: ${genState.error}', style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
          ],
        ),
      ),
    );
  }
}
