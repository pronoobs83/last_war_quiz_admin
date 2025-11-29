import 'package:flutter/foundation.dart';
import '../models/question.dart';
import '../services/quiz_service.dart';

class QuizProvider with ChangeNotifier {
  final QuizService _quizService = QuizService();

  List<Category> _categories = [];
  List<Question> _questions = [];
  bool _isLoading = false;
  String? _error;

  int _currentQuestionIndex = 0;
  int _score = 0;
  int _correctAnswers = 0;
  int _wrongAnswers = 0;
  int _timeRemaining = 0;

  List<Category> get categories => _categories;
  List<Question> get questions => _questions;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  int get currentQuestionIndex => _currentQuestionIndex;
  int get score => _score;
  int get correctAnswers => _correctAnswers;
  int get wrongAnswers => _wrongAnswers;
  int get timeRemaining => _timeRemaining;
  int get totalQuestions => _questions.length;
  
  Question? get currentQuestion =>
      _questions.isNotEmpty && _currentQuestionIndex < _questions.length
          ? _questions[_currentQuestionIndex]
          : null;

  bool get isQuizComplete => _currentQuestionIndex >= _questions.length;

  // Load categories
  Future<void> loadCategories() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _categories = await _quizService.getCategories();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load questions
  Future<void> loadQuestions({
    String? categoryId,
    String? difficulty,
    int limit = 10,
    String? questionType,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _questions = await _quizService.getQuestions(
        categoryId: categoryId,
        difficulty: difficulty,
        limit: limit,
        questionType: questionType,
      );
      
      _currentQuestionIndex = 0;
      _score = 0;
      _correctAnswers = 0;
      _wrongAnswers = 0;
      
      if (_questions.isNotEmpty) {
        _timeRemaining = _questions[0].timeLimit;
      }
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Verify answer
  Future<Map<String, dynamic>?> verifyAnswer(String userAnswer) async {
    if (currentQuestion == null) return null;

    try {
      final result = await _quizService.verifyAnswer(
        questionId: currentQuestion!.questionId,
        userAnswer: userAnswer,
      );

      if (result['is_correct'] == true) {
        _correctAnswers++;
        _score += result['points_earned'] ?? currentQuestion!.points;
      } else {
        _wrongAnswers++;
      }

      notifyListeners();
      return result;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  // Next question
  void nextQuestion() {
    if (_currentQuestionIndex < _questions.length - 1) {
      _currentQuestionIndex++;
      if (currentQuestion != null) {
        _timeRemaining = currentQuestion!.timeLimit;
      }
      notifyListeners();
    }
  }

  // Update timer
  void updateTimer(int seconds) {
    _timeRemaining = seconds;
    notifyListeners();
  }

  // Reset quiz
  void resetQuiz() {
    _currentQuestionIndex = 0;
    _score = 0;
    _correctAnswers = 0;
    _wrongAnswers = 0;
    _questions = [];
    _error = null;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
