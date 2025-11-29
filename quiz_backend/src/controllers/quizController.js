import { Question, Category, App } from '../models/index.js';
import { Op } from 'sequelize';

/**
 * Get questions for a quiz
 */
export const getQuestions = async (req, res) => {
  try {
    const { app_id, category_id, difficulty, limit = 10, question_type } = req.query;

    if (!app_id) {
      return res.status(400).json({
        success: false,
        message: 'app_id is required.'
      });
    }

    // Build query conditions
    const whereClause = {
      is_active: true,
      [Op.or]: [
        { app_id }, // App-specific questions
        { app_id: null } // Shared questions
      ]
    };

    if (category_id) {
      whereClause.category_id = category_id;
    }

    if (difficulty) {
      whereClause.difficulty = difficulty;
    }

    if (question_type) {
      whereClause.question_type = question_type;
    }

    // Get random questions
    const questions = await Question.findAll({
      where: whereClause,
      order: sequelize.random(),
      limit: parseInt(limit),
      include: [{
        model: Category,
        attributes: ['category_id', 'name']
      }]
    });

    // Remove correct answers from response (client should not see them)
    const sanitizedQuestions = questions.map(q => ({
      question_id: q.question_id,
      question_type: q.question_type,
      question_text: q.question_text,
      options: q.options,
      difficulty: q.difficulty,
      points: q.points,
      time_limit: q.time_limit,
      media_url: q.media_url,
      category: q.Category ? {
        category_id: q.Category.category_id,
        name: q.Category.name
      } : null
    }));

    res.status(200).json({
      success: true,
      data: {
        questions: sanitizedQuestions,
        count: sanitizedQuestions.length
      }
    });
  } catch (error) {
    console.error('Get questions error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to fetch questions.',
      error: error.message
    });
  }
};

/**
 * Verify answer and update statistics
 */
export const verifyAnswer = async (req, res) => {
  try {
    const { question_id, user_answer } = req.body;

    if (!question_id || user_answer === undefined) {
      return res.status(400).json({
        success: false,
        message: 'question_id and user_answer are required.'
      });
    }

    // Get question
    const question = await Question.findByPk(question_id);
    if (!question) {
      return res.status(404).json({
        success: false,
        message: 'Question not found.'
      });
    }

    // Check if answer is correct
    const isCorrect = user_answer.toString().toLowerCase() === question.correct_answer.toString().toLowerCase();

    // Update question statistics
    await question.increment('times_answered');
    if (isCorrect) {
      await question.increment('times_correct');
    }

    res.status(200).json({
      success: true,
      data: {
        is_correct: isCorrect,
        correct_answer: question.correct_answer,
        explanation: question.explanation,
        points_earned: isCorrect ? question.points : 0
      }
    });
  } catch (error) {
    console.error('Verify answer error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to verify answer.',
      error: error.message
    });
  }
};

/**
 * Get categories
 */
export const getCategories = async (req, res) => {
  try {
    const { app_id } = req.query;

    if (!app_id) {
      return res.status(400).json({
        success: false,
        message: 'app_id is required.'
      });
    }

    const categories = await Category.findAll({
      where: {
        [Op.or]: [
          { app_id },
          { app_id: null }
        ],
        is_active: true
      },
      order: [['sort_order', 'ASC'], ['name', 'ASC']],
      attributes: ['category_id', 'name', 'description', 'icon_url']
    });

    res.status(200).json({
      success: true,
      data: {
        categories,
        count: categories.length
      }
    });
  } catch (error) {
    console.error('Get categories error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to fetch categories.',
      error: error.message
    });
  }
};

export default {
  getQuestions,
  verifyAnswer,
  getCategories
};
