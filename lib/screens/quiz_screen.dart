import 'dart:async';

import 'package:flutter/material.dart';

import '../config.dart';
import '../data/question_bank.dart';
import '../widgets/item_image.dart';
import '../widgets/ui.dart';
import 'home_screen.dart' show categoryColors;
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
        _answer(-1); // time is up = wrong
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
    Future.delayed(const Duration(milliseconds: 1000), _next);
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

  Future<bool> _confirmExit() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: kCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Leave this quiz?'),
        content: const Text('You will lose your progress and get no reward.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep playing')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Leave', style: TextStyle(color: kRed))),
        ],
      ),
    );
    return leave ?? false;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Widget _option(int i, Question q) {
    final answered = _picked != null;
    final isCorrect = i == q.answer;
    final isPicked = i == _picked;
    var bg = Colors.white.withValues(alpha: 0.06);
    var border = Colors.white.withValues(alpha: 0.12);
    if (answered && isCorrect) {
      bg = kGreen.withValues(alpha: 0.22);
      border = kGreen;
    } else if (answered && isPicked) {
      bg = kRed.withValues(alpha: 0.22);
      border = kRed;
    }
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: answered ? null : () => _answer(i),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.10),
                  ),
                  child: Text(String.fromCharCode(65 + i),
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(q.options[i],
                      style: const TextStyle(
                          fontSize: 16.5, fontWeight: FontWeight.w600)),
                ),
                if (answered && isCorrect)
                  const Icon(Icons.check_circle_rounded, color: kGreen),
                if (answered && isPicked && !isCorrect)
                  const Icon(Icons.cancel_rounded, color: kRed),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final q = _questions[_index];
    final low = _timeLeft <= 5;
    final colors = categoryColors(widget.category);
    final total = _questions.length;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmExit() && mounted) Navigator.pop(context);
      },
      child: GameScaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    IconButton(
                      style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.08)),
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () async {
                        if (await _confirmExit() && mounted) {
                          Navigator.pop(context);
                        }
                      },
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              '${widget.category.emoji} ${widget.category.title}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 16)),
                          Text('Question ${_index + 1} of $total',
                              style: const TextStyle(
                                  color: Colors.white54, fontSize: 12)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text('⭐ $_score',
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 46,
                      height: 46,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox.expand(
                            child: CircularProgressIndicator(
                              value: _timeLeft / AppConfig.secondsPerQuestion,
                              strokeWidth: 5,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.12),
                              color: low ? kRed : kOrange,
                            ),
                          ),
                          Text('$_timeLeft',
                              style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 16,
                                  color: low ? kRed : Colors.white)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    for (var i = 0; i < total; i++)
                      Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          height: 6,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(3),
                            gradient: i <= _index
                                ? LinearGradient(colors: colors)
                                : null,
                            color: i <= _index
                                ? null
                                : Colors.white.withValues(alpha: 0.12),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 320),
                    transitionBuilder: (child, anim) => FadeTransition(
                      opacity: anim,
                      child: SlideTransition(
                        position: Tween<Offset>(
                                begin: const Offset(0.06, 0), end: Offset.zero)
                            .animate(anim),
                        child: child,
                      ),
                    ),
                    child: SingleChildScrollView(
                      key: ValueKey(_index),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (q.imageKey != null) ...[
                            ItemImage(
                              imageKey: q.imageKey,
                              label: q.identify ? null : q.imageLabel,
                              emoji: q.category.emoji,
                            ),
                            const SizedBox(height: 14),
                          ],
                          GlassCard(
                            padding: const EdgeInsets.all(18),
                            child: Text(q.text,
                                style: const TextStyle(
                                    fontSize: 20,
                                    height: 1.3,
                                    fontWeight: FontWeight.w800)),
                          ),
                          const SizedBox(height: 14),
                          for (var i = 0; i < q.options.length; i++)
                            _option(i, q),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
