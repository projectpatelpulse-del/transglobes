const express = require('express');
const router = express.Router();
const { verifyToken } = require('../middlewares/authMiddleware');
const { requireSupervisorOrAdmin } = require('../middlewares/rbacMiddleware');
const ctrl = require('../controllers/supervisorApiController');
const authCtrl = require('../controllers/supervisorAuthController');

// ─── PUBLIC ROUTES (No Token Required) ───────────────────────────────────────
// Inhe hamesha top par rakhein taaki global middleware inhe affect na kare
router.post('/auth/register', authCtrl.register);
router.post('/auth/login',    authCtrl.login);

// ─── PROTECTED ROUTES (Token Required) ───────────────────────────────────────
// Iske niche ke saare routes verifyToken aur Role check se pass honge
router.use(verifyToken);

router.get ('/auth/me',              authCtrl.getMe);
router.post('/auth/logout',          authCtrl.logout);
router.put ('/auth/change-password', authCtrl.changePassword);

// ─── OPERATIONAL ROUTES (Supervisor/Admin Only) ──────────────────────────────
router.use(requireSupervisorOrAdmin);

router.get('/queue', ctrl.queue);
router.post('/queue/:bookingId/claim', ctrl.claimBooking);
router.post('/roadmap', ctrl.createRoadmap);
router.get('/roadmap/:roadmapId', ctrl.getRoadmap);
router.post('/roadmap/:roadmapId/segments', ctrl.addSegment);
router.put('/roadmap/:roadmapId/segments/:segId', ctrl.updateSegment);
router.delete('/roadmap/:roadmapId/segments/:segId', ctrl.deleteSegment);
router.post('/roadmap/:roadmapId/approve', ctrl.approveRoadmap);
router.put('/roadmap/:roadmapId/pricing', ctrl.adjustPricing);
router.get('/drivers/available', ctrl.availableDrivers);
router.get('/shipments/active', ctrl.activeShipments);

module.exports = router;
