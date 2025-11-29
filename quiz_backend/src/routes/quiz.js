import express from 'express';
import { getQuestions, verifyAnswer, getCategories } from '../controllers/quizController.js';
import { authenticate, optionalAuthenticate } from '../middleware/auth.js';

const router = express.Router();

// Public routes (no auth required)
router.get('/categories', getCategories);

// Protected routes
router.get('/questions', authenticate, getQuestions);
router.post('/verify', authenticate, verifyAnswer);

export default router;
