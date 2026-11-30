import 'dart:async';

import 'package:flutter/material.dart';

import '../config.dart';
import '../data/question_bank.dart';
import '../main.dart';
import '../widgets/item_image.dart';
import 'result_screen.dart';

class QuizScreen extends StatefulWidget {
  final QuizCategory category;
  const QuizScreen({super.key, required this.category});
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late final List<Question> _questions;
  int _index = 0;
  int _score = 0;
  int? _picked;
  int _timeLeft = AppConfig.secondsPerQuestion;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _questions = QuestionBank.build(widget.category, AppConfig.questionsPerQuiz);
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timeLeft = AppConfig.secondsPerQuestion;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_timeLeft <= 1) {
        t.cancel();
        _answer(-1); // time khatam = galat
      } else {
        setState(() => _timeLeft--);
      }
    });
  }

  void _answer(int i) {
    if (_picked != null) return;
    _timer?.cancel();
    setState(() {
      _picked = i;
      if (i == _questions[_index].answer) _score++;
    });
    Future.delayed(const Duration(milliseconds: 900), _next);
  }

  void _next() {
    if (!mounted) return;
    if (_index + 1 >= _questions.length) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(score: _score, total: _questions.length),
        ),
      );
      return;
    }
    setState(() {
      _index++;
      _picked = null;
    });
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Color _optionColor(int i) {
    if (_picked == null) return kCard;
    if (i == _questions[_index].answer) return Colors.green.shade700;
    if (i == _picked) return Colors.red.shade700;
    return kCard;
  }

  @override
  Widget build(BuildContext context) {
    final q = _questions[_index];
    final low = _timeLeft <= 5;
    return Scaffold(
      appBar: AppBar(
          title: Text('${widget.category.emoji} ${widget.category.title}')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text('Sawal ${_index + 1}/${_questions.length}',
                      style: const TextStyle(color: Colors.white70)),
                  const Spacer(),
                  Icon(Icons.timer, color: low ? Colors.red : kOrange),
                  const SizedBox(width: 4),
                  Text('$_timeLeft s',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: low ? Colors.red : kOrange)),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: _timeLeft / AppConfig.secondsPerQuestion,
                color: low ? Colors.red : kOrange,
              ),
              const SizedBox(height: 16),
              if (q.imageKey != null) ...[
                ItemImage(
                  imageKey: q.imageKey,
                  label: q.identify ? null : q.imageLabel,
                  emoji: q.category.emoji,
                ),
                const SizedBox(height: 16),
              ],
              Text(q.text,
                  style: const TextStyle(
                      fontSize: 21, fontWeight: FontWeight.bold)),
              const SizedBox(height: 18),
              for (var i = 0; i < q.options.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    color: _optionColor(i),
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => _answer(i),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 15, horizontal: 18),
                        child: Text(q.options[i],
                            style: const TextStyle(fontSize: 17)),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              Text('Score: $_score',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white60)),
            ],
          ),
        ),
      ),
    );
  }
}
