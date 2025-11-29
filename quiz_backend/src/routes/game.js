import express from 'express';
import { startGame, submitGameResults, getGameHistory } from '../controllers/gameController.js';
import { authenticate } from '../middleware/auth.js';

const router = express.Router();

// All game routes require authentication
router.post('/start', authenticate, startGame);
router.post('/submit', authenticate, submitGameResults);
router.get('/history', authenticate, getGameHistory);

export default router;
