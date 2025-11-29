import express from 'express';
import { getAppProfile, updateCoins, regenerateLives, useLife } from '../controllers/profileController.js';
import { authenticate } from '../middleware/auth.js';

const router = express.Router();

// All profile routes require authentication
router.get('/:app_id', authenticate, getAppProfile);
router.post('/coins', authenticate, updateCoins);
router.post('/lives/regenerate', authenticate, regenerateLives);
router.post('/lives/use', authenticate, useLife);

export default router;
