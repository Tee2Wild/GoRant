import { Router } from 'express';
import { RantOfTheDayController } from '../controllers/rantOfTheDayController';

const router = Router();

/**
 * Rant of the Day Routes
 * Base path: /api/daily
 */

// Get current rant of the day
router.get('/', RantOfTheDayController.getCurrentRantOfTheDay);

// Get potential rant of the day (top from last 24 hours)
router.get('/preview', RantOfTheDayController.getRantOfTheDay);

// Get top rants from last 24 hours (analysis/debugging)
router.get('/top', RantOfTheDayController.getTopRantsLast24Hours);

// Get rant of the day history
router.get('/history', RantOfTheDayController.getRantOfTheDayHistory);

// Check if a specific rant is the rant of the day
router.get('/check/:rantId', RantOfTheDayController.isRantOfTheDay);

// Get detailed scoring analysis for a rant
router.get('/analysis/:rantId', RantOfTheDayController.getRantScoringAnalysis);

// Admin/System endpoints (should be protected in production)
router.post('/update', RantOfTheDayController.updateRantOfTheDay);
router.post('/run-daily', RantOfTheDayController.runDailyRantSelection);

export default router;