import 'package:flutter/material.dart';

class Question {
  const Question({required this.text, required this.options, required this.answerIndex});

  final String text;
  final List<String> options;
  final int answerIndex;
}

const List<Question> questions = [
  Question(text: 'Which language is used to write Flutter apps?',
      options: ['Kotlin', 'Swift', 'Dart', 'Java'], answerIndex: 2),
  Question(text: 'Which company created Flutter?',
      options: ['Google', 'Apple', 'Microsoft', 'Meta'], answerIndex: 0),
  Question(text: 'Which widget arranges its children vertically?',
      options: ['Row', 'Column', 'Stack', 'Wrap'], answerIndex: 1),
  Question(text: 'Which method tells Flutter that state has changed?',
      options: ['initState()', 'build()', 'dispose()', 'setState()'], answerIndex: 3),
  Question(text: 'Which file lists the dependencies of a Flutter project?',
      options: ['main.dart', 'pubspec.yaml', 'build.gradle', 'README.md'], answerIndex: 1),
  Question(text: 'What does hot reload do?',
      options: [
        'Restarts the phone',
        'Publishes the app',
        'Applies code changes while keeping state',
        'Deletes the app data',
      ], answerIndex: 2),
  Question(text: 'Which widget gives a basic Material page layout?',
      options: ['Scaffold', 'Container', 'Padding', 'Center'], answerIndex: 0),
  Question(text: 'Which keyword declares a compile-time constant in Dart?',
      options: ['var', 'late', 'dynamic', 'const'], answerIndex: 3),
  Question(text: 'Which widget creates a scrollable list of items?',
      options: ['SizedBox', 'ListView', 'AppBar', 'Icon'], answerIndex: 1),
  Question(text: 'In Dart, what does the type int? mean?',
      options: [
        'An int or null',
        'An int that never changes',
        'A decimal number',
        'A list of ints',
      ], answerIndex: 0),
];

void main() => runApp(const QuizApp());

class QuizApp extends StatelessWidget {
  const QuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Basics Quiz',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      home: const QuizScreen(),
    );
  }
}

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _index = 0;
  int _score = 0;
  int? _selected;
  bool _finished = false;

  void _select(int option) {
    if (_selected != null) return; // prevents double scoring
    setState(() {
      _selected = option;
      if (option == questions[_index].answerIndex) _score++;
    });
  }

  void _next() {
    setState(() {
      if (_index == questions.length - 1) {
        _finished = true;
      } else {
        _index++;
        _selected = null;
      }
    });
  }

  void _restart() {
    setState(() {
      _index = 0;
      _score = 0;
      _selected = null;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Flutter Basics Quiz'), centerTitle: true),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: _finished ? _buildResults() : _buildQuestion(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuestion() {
    final question = questions[_index];
    final answered = _selected != null;
    final isCorrect = _selected == question.answerIndex;
    final isLast = _index == questions.length - 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Question ${_index + 1} of ${questions.length}     Score: $_score'),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: (_index + (answered ? 1 : 0)) / questions.length,
          minHeight: 8,
        ),
        const SizedBox(height: 24),
        Text(question.text, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        for (int i = 0; i < question.options.length; i++) _buildOption(question, i),
        if (answered) ...[
          const SizedBox(height: 12),
          Text(
            isCorrect
                ? 'Correct!'
                : 'Wrong. The answer is: ${question.options[question.answerIndex]}',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: isCorrect ? Colors.green.shade800 : Colors.red.shade800,
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: _next, child: Text(isLast ? 'See results' : 'Next')),
        ],
      ],
    );
  }

  Widget _buildOption(Question question, int i) {
    Color? color;
    IconData? icon;
    if (_selected != null) {
      if (i == question.answerIndex) {
        color = Colors.green.shade100;
        icon = Icons.check_circle;
      } else if (i == _selected) {
        color = Colors.red.shade100;
        icon = Icons.cancel;
      }
    }

    return Card(
      color: color,
      child: ListTile(
        title: Text(question.options[i]),
        trailing: icon == null ? null : Icon(icon),
        onTap: _selected == null ? () => _select(i) : null,
      ),
    );
  }

  Widget _buildResults() {
    final String message;
    if (_score == questions.length) {
      message = 'Perfect score! Excellent work.';
    } else if (_score >= 7) {
      message = 'Great job! You know your basics well.';
    } else if (_score >= 4) {
      message = 'Good try. A little more practice will help.';
    } else {
      message = 'Keep learning and try again!';
    }

    return Column(
      children: [
        const Icon(Icons.emoji_events, size: 80, color: Colors.amber),
        const SizedBox(height: 16),
        Text('$_score / ${questions.length}',
            style: const TextStyle(fontSize: 44, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18)),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _restart,
          icon: const Icon(Icons.refresh),
          label: const Text('Try again'),
        ),
      ],
    );
  }
}
