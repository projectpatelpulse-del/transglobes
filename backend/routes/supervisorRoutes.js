const express = require('express');
const router = express.Router();
const { verifyToken } = require('../middlewares/authMiddleware');
const { requireSupervisorOrAdmin } = require('../middlewares/rbacMiddleware');
const ctrl = require('../controllers/supervisorApiController');
const authCtrl = require('../controllers/supervisorAuthController'); //  add this one

// ─── Public Auth Routes (NO token needed) ────────────────────────────────────
router.post('/auth/register', authCtrl.register);
router.post('/auth/login',    authCtrl.login);

// ─── Protected Auth Routes (token needed) ────────────────────────────────────
router.get ('/auth/me',              verifyToken, authCtrl.getMe);
router.post('/auth/logout',          verifyToken, authCtrl.logout);
router.put ('/auth/change-password', verifyToken, authCtrl.changePassword);


// ─── Existing Supervisor Panel Routes ────────────────────────────────────────

router.use(verifyToken, requireSupervisorOrAdmin);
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



// Dashboard Analytics
router.get('/stats/weekly', ctrl.weeklyStats);
router.get('/drivers/status', ctrl.driverStatusOverview);

// Fleet Management
router.get('/fleet', ctrl.getFleetVehicles);
router.post('/fleet', ctrl.addVehicle);
router.put('/fleet/:id/status', ctrl.updateVehicleStatus);
router.get('/fleet/:id/location', ctrl.getVehicleLocation);

//Routes for live Tracking 
router.post('/live-tracking/update', ctrl.updateLiveLocation);

router.get('/live-tracking', ctrl.getLiveFleet);

router.get('/live-tracking/shipments/active', ctrl.getActiveShipments);

router.get('/live-tracking/:bookingId', ctrl.getShipmentTracking);

module.exports = router;
