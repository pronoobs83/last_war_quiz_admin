import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/quiz_provider.dart';
import '../providers/auth_provider.dart';
import '../services/game_service.dart';
import '../models/game_session.dart';

class QuizScreen extends StatefulWidget {
  final String gameMode;

  const QuizScreen({super.key, required this.gameMode});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final GameService _gameService = GameService();
  GameSession? _gameSession;
  Timer? _timer;
  int _timeRemaining = 0;
  String? _selectedAnswer;
  bool _isAnswered = false;
  bool _isLoading = true;
  int _startTime = 0;

  @override
  void initState() {
    super.initState();
    _initializeQuiz();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _initializeQuiz() async {
    try {
      // Start game session
      _gameSession = await _gameService.startGame(gameMode: widget.gameMode);
      _startTime = DateTime.now().millisecondsSinceEpoch;

      // Load questions
      if (mounted) {
        final quizProvider = Provider.of<QuizProvider>(context, listen: false);
        
        // Load questions based on game mode
        String? questionType;
        if (widget.gameMode == 'true_false') {
          questionType = 'true_false';
        }

        await quizProvider.loadQuestions(
          limit: 10,
          questionType: questionType,
        );

        if (quizProvider.currentQuestion != null) {
          _timeRemaining = quizProvider.currentQuestion!.timeLimit;
          _startTimer();
        }

        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
        Navigator.of(context).pop();
      }
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_timeRemaining > 0) {
          _timeRemaining--;
        } else {
          _handleTimeout();
        }
      });
    });
  }

  void _handleTimeout() {
    _timer?.cancel();
    if (!_isAnswered) {
      _submitAnswer(''); // Empty answer for timeout
    }
  }

  Future<void> _submitAnswer(String answer) async {
    if (_isAnswered) return;

    setState(() {
      _selectedAnswer = answer;
      _isAnswered = true;
    });

    _timer?.cancel();

    final quizProvider = Provider.of<QuizProvider>(context, listen: false);
    final result = await quizProvider.verifyAnswer(answer);

    if (result != null && mounted) {
      // Show result dialog
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: Text(
            result['is_correct'] ? '✅ Correct!' : '❌ Wrong!',
            style: TextStyle(
              color: result['is_correct'] ? Colors.green : Colors.red,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!result['is_correct'])
                Text('Correct answer: ${result['correct_answer']}'),
              if (result['explanation'] != null) ...[
                const SizedBox(height: 8),
                Text(result['explanation']),
              ],
              const SizedBox(height: 8),
              Text('Points: +${result['points_earned'] ?? 0}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _nextQuestion();
              },
              child: const Text('Next'),
            ),
          ],
        ),
      );
    }
  }

  void _nextQuestion() {
    final quizProvider = Provider.of<QuizProvider>(context, listen: false);
    
    if (quizProvider.isQuizComplete) {
      _finishQuiz();
    } else {
      quizProvider.nextQuestion();
      setState(() {
        _selectedAnswer = null;
        _isAnswered = false;
        _timeRemaining = quizProvider.currentQuestion?.timeLimit ?? 30;
      });
      _startTimer();
    }
  }

  Future<void> _finishQuiz() async {
    _timer?.cancel();

    final quizProvider = Provider.of<QuizProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    final timeTaken = ((DateTime.now().millisecondsSinceEpoch - _startTime) / 1000).round();

    try {
      // Submit game results
      if (_gameSession != null) {
        final result = await _gameService.submitGameResults(
          sessionId: _gameSession!.sessionId,
          score: quizProvider.score,
          correctAnswers: quizProvider.correctAnswers,
          wrongAnswers: quizProvider.wrongAnswers,
          timeTaken: timeTaken,
        );

        // Refresh profile to get updated coins and level
        await authProvider.refreshProfile();

        if (mounted) {
          // Show results screen
          await showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => AlertDialog(
              title: const Text('🎉 Quiz Complete!'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Score: ${quizProvider.score}'),
                  Text('Correct: ${quizProvider.correctAnswers}'),
                  Text('Wrong: ${quizProvider.wrongAnswers}'),
                  const Divider(),
                  Text('Coins earned: +${result['coins_earned']}'),
                  Text('XP earned: +${result['experience_earned']}'),
                  Text('New level: ${result['new_level']}'),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).pop(); // Go back to home
                  },
                  child: const Text('Done'),
                ),
              ],
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Loading...')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Consumer<QuizProvider>(
      builder: (context, quizProvider, child) {
        final question = quizProvider.currentQuestion;

        if (question == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Quiz')),
            body: const Center(child: Text('No questions available')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text('Question ${quizProvider.currentQuestionIndex + 1}/${quizProvider.totalQuestions}'),
            actions: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Center(
                  child: Text(
                    '$_timeRemaining s',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Progress bar
                LinearProgressIndicator(
                  value: (quizProvider.currentQuestionIndex + 1) / quizProvider.totalQuestions,
                  minHeight: 8,
                ),
                const SizedBox(height: 24),

                // Question
                Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Text(
                      question.questionText,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Options
                Expanded(
                  child: ListView.builder(
                    itemCount: question.options.length,
                    itemBuilder: (context, index) {
                      final option = question.options[index];
                      final isSelected = _selectedAnswer == option;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: ElevatedButton(
                          onPressed: _isAnswered ? null : () => _submitAnswer(option),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.all(16),
                            backgroundColor: isSelected
                                ? Theme.of(context).primaryColor
                                : null,
                          ),
                          child: Text(
                            option,
                            style: TextStyle(
                              fontSize: 16,
                              color: isSelected ? Colors.white : null,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Score display
                Card(
                  color: Colors.grey[100],
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Text('Score: ${quizProvider.score}'),
                        Text('✅ ${quizProvider.correctAnswers}'),
                        Text('❌ ${quizProvider.wrongAnswers}'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
