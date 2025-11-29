import express from 'express';
import { getLeaderboard, getUserRank } from '../controllers/leaderboardController.js';
import { authenticate, optionalAuthenticate } from '../middleware/auth.js';

const router = express.Router();

// Public leaderboard view
router.get('/', optionalAuthenticate, getLeaderboard);

// User's rank (requires auth)
router.get('/rank', authenticate, getUserRank);

export default router;
