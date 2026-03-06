"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
const express_1 = require("express");
const rantController_1 = require("../controllers/rantController");
const auth_1 = require("../middleware/auth");
const router = (0, express_1.Router)();
/**
 * Rant routes
 */
// GET /api/rants - Get all rants with pagination
router.get('/', rantController_1.RantController.getRants);
// GET /api/rants/search - Search rants
router.get('/search', rantController_1.RantController.searchRants);
// GET /api/rants/:id - Get rant by ID
router.get('/:id', rantController_1.RantController.getRantById);
// POST /api/rants - Create a new rant (authenticated or anonymous)
router.post('/', auth_1.authenticate, rantController_1.RantController.createRant);
// PUT /api/rants/:id - Update rant (authenticated only)
router.put('/:id', auth_1.authenticate, rantController_1.RantController.updateRant);
// DELETE /api/rants/:id - Delete rant (authenticated only)
router.delete('/:id', auth_1.authenticate, rantController_1.RantController.deleteRant);
exports.default = router;
//# sourceMappingURL=rantRoutes.js.map