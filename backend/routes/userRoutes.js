const express = require('express');
const router = express.Router();
const userController = require('../controllers/userController');
const { verifyToken, optionalVerifyToken } = require('../middlewares/authMiddleware'); //add this 

// Public routes for OTP-based registration

// ⚠️ Keep for existing mobile users but new users created by admin only
router.post('/register-phone', userController.registerPhone);
router.post('/save-name', userController.saveName);
router.post('/location', userController.saveSavedLocation);

// Profile routes (by phone number)
router.get('/profile', verifyToken, userController.getProfile);
router.put('/profile', verifyToken, userController.updateProfile);
router.get('/profile/:mobileNumber', verifyToken, userController.getProfile);
router.put('/profile/:mobileNumber', verifyToken, userController.updateProfile);
router.post('/fcm-token', userController.updateFCMToken);


// GET /api/user/booking/:bookingId/driver-details
// User calls this after driver accepts to see driver info
router.get('/booking/:bookingId/driver-details', optionalVerifyToken, userController.getDriverDetailsForUser);


// REGISTER
router.post('/auth/register', userController.register);  //add this registration Route

// ─── User Auth ────────────────────────────────────────────────────────────────
// POST /api/user/auth/login → User logs in with email + password //add this line
router.post('/auth/login', userController.login);

module.exports = router;
