"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
const express_1 = require("express");
const rantOfTheDayController_1 = require("../controllers/rantOfTheDayController");
const router = (0, express_1.Router)();
/**
 * Rant of the Day Routes
 * Base path: /api/daily
 */
// Get current rant of the day
router.get('/', rantOfTheDayController_1.RantOfTheDayController.getCurrentRantOfTheDay);
// Get potential rant of the day (top from last 24 hours)
router.get('/preview', rantOfTheDayController_1.RantOfTheDayController.getRantOfTheDay);
// Get top rants from last 24 hours (analysis/debugging)
router.get('/top', rantOfTheDayController_1.RantOfTheDayController.getTopRantsLast24Hours);
// Get rant of the day history
router.get('/history', rantOfTheDayController_1.RantOfTheDayController.getRantOfTheDayHistory);
// Check if a specific rant is the rant of the day
router.get('/check/:rantId', rantOfTheDayController_1.RantOfTheDayController.isRantOfTheDay);
// Get detailed scoring analysis for a rant
router.get('/analysis/:rantId', rantOfTheDayController_1.RantOfTheDayController.getRantScoringAnalysis);
// Admin/System endpoints (should be protected in production)
router.post('/update', rantOfTheDayController_1.RantOfTheDayController.updateRantOfTheDay);
router.post('/run-daily', rantOfTheDayController_1.RantOfTheDayController.runDailyRantSelection);
exports.default = router;
//# sourceMappingURL=daily.js.map