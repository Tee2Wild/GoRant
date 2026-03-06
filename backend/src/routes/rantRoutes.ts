import { Router } from 'express';
import { RantController } from '../controllers/rantController';
import { authenticate } from '../middleware/auth';

const router = Router();

/**
 * Rant routes
 */

// GET /api/rants - Get all rants with pagination
router.get('/', RantController.getRants);

// GET /api/rants/search - Search rants
router.get('/search', RantController.searchRants);

// GET /api/rants/:id - Get rant by ID
router.get('/:id', RantController.getRantById);

// POST /api/rants - Create a new rant (authenticated or anonymous)
router.post('/', authenticate, RantController.createRant);

// PUT /api/rants/:id - Update rant (authenticated only)
router.put('/:id', authenticate, RantController.updateRant);

// DELETE /api/rants/:id - Delete rant (authenticated only)
router.delete('/:id', authenticate, RantController.deleteRant);

export default router;