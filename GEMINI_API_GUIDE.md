# Google Gemini API Integration Guide

This guide explains how to integrate and use Google Gemini API for AI-powered quiz generation in the AI Quiz App.

## Table of Contents
1. [Getting API Key](#getting-api-key)
2. [API Configuration](#api-configuration)
3. [API Usage](#api-usage)
4. [Prompt Engineering](#prompt-engineering)
5. [Error Handling](#error-handling)
6. [Best Practices](#best-practices)
7. [Troubleshooting](#troubleshooting)

## Getting API Key

### Step 1: Access Google AI Studio

1. Visit [Google AI Studio](https://makersuite.google.com/app/apikey)
2. Sign in with your Google account
3. Accept the terms of service if prompted

### Step 2: Create API Key

1. Click **"Create API Key"** or **"Get API Key"**
2. Select an existing Google Cloud project or create a new one
3. Your API key will be generated and displayed
4. **IMPORTANT**: Copy and save the API key securely
5. Never commit API keys to version control

### Step 3: Enable Billing (if required)

For production use:
1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Select your project
3. Navigate to **Billing**
4. Set up a billing account
5. Note: Gemini API has a free tier, but may require billing setup

## API Configuration

### Method 1: Direct Configuration (Development Only)

**lib/constants/app_constants.dart:**
```dart
class AppConstants {
  static const String geminiApiKey = 'YOUR_API_KEY_HERE';
}
```

⚠️ **Warning**: Never commit actual API keys to repositories!

### Method 2: Environment Variables (Recommended)

#### Setup:

1. Install flutter_dotenv:
```bash
flutter pub add flutter_dotenv
```

2. Create `.env` file in project root:
```
GEMINI_API_KEY=your_actual_api_key_here
```

3. Add `.env` to `.gitignore`:
```
.env
```

4. Update `pubspec.yaml`:
```yaml
flutter:
  assets:
    - .env
```

5. Load in `main.dart`:
```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();
  
  // Initialize Firebase and run app
  await Firebase.initializeApp();
  runApp(MyApp());
}
```

6. Use in code:
```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

final apiKey = dotenv.env['GEMINI_API_KEY'] ?? '';
geminiService.initialize(apiKey);
```

### Method 3: Firebase Remote Config (Production)

For dynamic API key management:

1. Add firebase_remote_config:
```bash
flutter pub add firebase_remote_config
```

2. Configure in Firebase Console
3. Fetch and activate in app:
```dart
final remoteConfig = FirebaseRemoteConfig.instance;
await remoteConfig.setConfigSettings(RemoteConfigSettings(
  fetchTimeout: const Duration(minutes: 1),
  minimumFetchInterval: const Duration(hours: 1),
));
await remoteConfig.fetchAndActivate();
final apiKey = remoteConfig.getString('gemini_api_key');
```

## API Usage

### Initialize Gemini Service

```dart
import 'package:google_generative_ai/google_generative_ai.dart';

final geminiService = GeminiService();
geminiService.initialize('YOUR_API_KEY');
```

### Generate Quiz Questions

```dart
try {
  final questions = await geminiService.generateQuiz(
    topic: 'World History',
    difficulty: 'Medium',
    numberOfQuestions: 10,
  );
  
  print('Generated ${questions.length} questions');
} catch (e) {
  print('Error: $e');
}
```

### API Request Flow

```
1. User selects quiz options (category, difficulty, topic, number)
   ↓
2. App creates prompt with specifications
   ↓
3. Send request to Gemini API
   ↓
4. Gemini generates questions in JSON format
   ↓
5. App parses JSON response
   ↓
6. Convert to QuestionModel objects
   ↓
7. Create QuizModel with questions
   ↓
8. Navigate to quiz play screen
```

## Prompt Engineering

### Basic Prompt Structure

```
Generate a quiz with {number} questions about {topic} at {difficulty} level.

IMPORTANT: Return ONLY a valid JSON array, with no additional text.

Each question should follow this exact JSON structure:
{
  "question": "The question text here?",
  "options": ["Option A", "Option B", "Option C", "Option D"],
  "correct_answer": "The exact correct option text",
  "explanation": "Brief explanation of why this is correct"
}

Requirements:
- All 4 options must be plausible
- The correct_answer must EXACTLY match one of the options
- Questions should be appropriate for {difficulty} level
- Return ONLY the JSON array, no other text
```

### Advanced Prompt Techniques

#### 1. Category-Specific Prompts

```dart
String _getCategoryPrompt(String category, String difficulty) {
  switch (category) {
    case 'Mathematics':
      return 'Generate mathematical problems focusing on calculations, '
             'formulas, and problem-solving at $difficulty level.';
    case 'Science':
      return 'Generate science questions covering physics, chemistry, '
             'and biology concepts at $difficulty level.';
    case 'History':
      return 'Generate historical questions about events, dates, '
             'and significant figures at $difficulty level.';
    // ... more categories
  }
}
```

#### 2. Difficulty-Adjusted Prompts

```dart
String _getDifficultyInstructions(String difficulty) {
  switch (difficulty) {
    case 'Easy':
      return 'Questions should be straightforward and suitable for '
             'beginners. Use simple language and basic concepts.';
    case 'Medium':
      return 'Questions should require moderate knowledge and '
             'understanding. Include some analytical thinking.';
    case 'Hard':
      return 'Questions should be challenging and require deep '
             'knowledge. Include complex scenarios and edge cases.';
  }
}
```

#### 3. Format Enforcement

```dart
final prompt = '''
$basePrompt

CRITICAL FORMAT REQUIREMENTS:
1. Response must be a valid JSON array starting with [ and ending with ]
2. No markdown formatting (no ```json or ``` blocks)
3. No explanatory text before or after the JSON
4. Each question must have exactly 4 options
5. correct_answer must be identical to one option (case-sensitive)

Example:
[
  {
    "question": "What is 2 + 2?",
    "options": ["3", "4", "5", "6"],
    "correct_answer": "4",
    "explanation": "2 + 2 equals 4 by basic addition."
  }
]
''';
```

### Prompt Examples by Subject

#### Mathematics
```
Generate 10 mathematics questions about algebra at Medium difficulty.
Focus on:
- Linear equations
- Quadratic functions
- Basic calculus concepts
- Word problems involving real-world scenarios
```

#### Science
```
Generate 10 science questions about physics at Hard difficulty.
Focus on:
- Newton's laws of motion
- Energy and momentum
- Thermodynamics
- Wave properties
Include numerical problems where appropriate.
```

#### History
```
Generate 10 history questions about World War II at Medium difficulty.
Focus on:
- Key events and dates
- Major battles
- Important leaders
- Impact on different nations
```

## Error Handling

### Common Errors and Solutions

#### 1. API Key Invalid

```dart
try {
  await geminiService.generateQuiz(...);
} catch (e) {
  if (e.toString().contains('API key')) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('API Error'),
        content: Text('Invalid Gemini API key. Please check configuration.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }
}
```

#### 2. Quota Exceeded

```dart
if (e.toString().contains('quota')) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Quota Exceeded'),
      content: Text(
        'API quota has been exceeded. Please try again later or '
        'upgrade your plan.'
      ),
    ),
  );
}
```

#### 3. Network Error

```dart
if (e.toString().contains('network') || 
    e.toString().contains('connection')) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Connection Error'),
      content: Text('Please check your internet connection and try again.'),
    ),
  );
}
```

#### 4. JSON Parse Error

```dart
try {
  final questions = _parseResponse(response.text!);
} catch (e) {
  print('Parse error: $e');
  // Return fallback questions
  return _getFallbackQuestions();
}
```

### Comprehensive Error Handler

```dart
Future<List<QuestionModel>> generateQuizWithErrorHandling({
  required String topic,
  required String difficulty,
  required int numberOfQuestions,
}) async {
  try {
    return await geminiService.generateQuiz(
      topic: topic,
      difficulty: difficulty,
      numberOfQuestions: numberOfQuestions,
    );
  } on GeminiException catch (e) {
    switch (e.code) {
      case 'INVALID_API_KEY':
        throw Exception('Please configure a valid Gemini API key');
      case 'QUOTA_EXCEEDED':
        throw Exception('API quota exceeded. Try again later');
      case 'RATE_LIMIT':
        throw Exception('Too many requests. Please wait a moment');
      default:
        throw Exception('Gemini API error: ${e.message}');
    }
  } on NetworkException {
    throw Exception('Network error. Check your connection');
  } catch (e) {
    throw Exception('Failed to generate quiz: $e');
  }
}
```

## Best Practices

### 1. API Key Security

✅ **DO:**
- Store API keys in environment variables
- Use backend proxy for API calls in production
- Rotate API keys regularly
- Set up usage alerts in Google Cloud Console

❌ **DON'T:**
- Commit API keys to version control
- Share API keys publicly
- Hard-code API keys in client code
- Use the same key across all environments

### 2. Rate Limiting

```dart
class RateLimiter {
  static final RateLimiter _instance = RateLimiter._internal();
  factory RateLimiter() => _instance;
  RateLimiter._internal();

  DateTime? _lastRequestTime;
  static const _minRequestInterval = Duration(seconds: 2);

  Future<void> waitIfNeeded() async {
    if (_lastRequestTime != null) {
      final elapsed = DateTime.now().difference(_lastRequestTime!);
      if (elapsed < _minRequestInterval) {
        await Future.delayed(_minRequestInterval - elapsed);
      }
    }
    _lastRequestTime = DateTime.now();
  }
}

// Usage
await RateLimiter().waitIfNeeded();
final questions = await geminiService.generateQuiz(...);
```

### 3. Caching Responses

```dart
class QuizCache {
  final Map<String, List<QuestionModel>> _cache = {};
  
  String _getCacheKey(String topic, String difficulty, int count) {
    return '$topic-$difficulty-$count';
  }
  
  List<QuestionModel>? get(String topic, String difficulty, int count) {
    return _cache[_getCacheKey(topic, difficulty, count)];
  }
  
  void set(String topic, String difficulty, int count, 
           List<QuestionModel> questions) {
    _cache[_getCacheKey(topic, difficulty, count)] = questions;
  }
}
```

### 4. Fallback Content

Always have fallback questions in case API fails:

```dart
List<QuestionModel> _getFallbackQuestions() {
  return [
    QuestionModel(
      question: 'What is the capital of France?',
      options: ['London', 'Berlin', 'Paris', 'Madrid'],
      correctAnswer: 'Paris',
      explanation: 'Paris is the capital city of France.',
    ),
    // ... more fallback questions
  ];
}
```

### 5. Progress Indication

Show loading states during API calls:

```dart
setState(() => _isGenerating = true);
try {
  final questions = await geminiService.generateQuiz(...);
  // Handle success
} finally {
  setState(() => _isGenerating = false);
}
```

## API Limits and Quotas

### Free Tier Limits (as of 2024)

- **Requests per minute**: 60
- **Requests per day**: 1,500
- **Tokens per minute**: 32,000
- **Tokens per day**: 50,000

### Monitoring Usage

1. Visit [Google Cloud Console](https://console.cloud.google.com/)
2. Navigate to **APIs & Services > Dashboard**
3. Select **Generative Language API**
4. View usage metrics and set up alerts

### Cost Optimization

1. **Cache results**: Store generated quizzes locally
2. **Batch requests**: Generate multiple quizzes at once
3. **Optimize prompts**: Shorter prompts = fewer tokens
4. **Use appropriate models**: Choose the right model for your needs

## Testing

### Unit Tests

```dart
void main() {
  group('GeminiService', () {
    late GeminiService geminiService;
    
    setUp(() {
      geminiService = GeminiService();
      geminiService.initialize('test_api_key');
    });
    
    test('generates correct number of questions', () async {
      final questions = await geminiService.generateQuiz(
        topic: 'Test Topic',
        difficulty: 'Medium',
        numberOfQuestions: 5,
      );
      
      expect(questions.length, 5);
    });
    
    test('questions have required fields', () async {
      final questions = await geminiService.generateQuiz(
        topic: 'Test Topic',
        difficulty: 'Medium',
        numberOfQuestions: 1,
      );
      
      expect(questions.first.question, isNotEmpty);
      expect(questions.first.options.length, 4);
      expect(questions.first.correctAnswer, isNotEmpty);
    });
  });
}
```

### Integration Tests

```dart
void main() {
  testWidgets('Quiz generation flow', (tester) async {
    await tester.pumpWidget(MyApp());
    
    // Navigate to quiz generator
    await tester.tap(find.byType(CategoryCard).first);
    await tester.pumpAndSettle();
    
    // Generate quiz
    await tester.tap(find.text('Generate Quiz'));
    await tester.pump();
    
    // Wait for generation
    await tester.pump(Duration(seconds: 5));
    
    // Verify quiz screen is shown
    expect(find.byType(QuizPlayScreen), findsOneWidget);
  });
}
```

## Troubleshooting

### Problem: "API key not valid"

**Solutions:**
1. Verify API key is correct (no extra spaces)
2. Ensure API is enabled in Google Cloud Console
3. Check if billing is set up (if required)
4. Try regenerating the API key

### Problem: Empty or invalid response

**Solutions:**
1. Check your prompt format
2. Verify JSON parsing logic
3. Implement fallback mechanism
4. Add more specific instructions to prompt

### Problem: Inconsistent question quality

**Solutions:**
1. Improve prompt specificity
2. Add examples in the prompt
3. Implement validation logic
4. Regenerate if quality is poor

### Problem: Rate limit errors

**Solutions:**
1. Implement request throttling
2. Add exponential backoff
3. Cache generated content
4. Upgrade API plan if needed

## Additional Resources

- [Gemini API Documentation](https://ai.google.dev/docs)
- [Google AI Studio](https://makersuite.google.com/)
- [Prompt Engineering Guide](https://ai.google.dev/docs/prompt_best_practices)
- [API Pricing](https://ai.google.dev/pricing)

## Support

For API-related issues:
- Check [API Status](https://status.cloud.google.com/)
- Visit [Google Cloud Support](https://cloud.google.com/support)
- Ask on [Stack Overflow](https://stackoverflow.com/questions/tagged/google-gemini)
