import express from 'express';
import { register, login, oauthLogin, getProfile } from '../controllers/authController.js';
import { authenticate } from '../middleware/auth.js';

const router = express.Router();

// Public routes
router.post('/register', register);
router.post('/login', login);
router.post('/oauth', oauthLogin);

// Protected routes
router.get('/profile', authenticate, getProfile);

export default router;
