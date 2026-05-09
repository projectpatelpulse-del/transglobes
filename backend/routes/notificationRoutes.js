const express = require('express');
const router = express.Router();
const { verifyToken } = require('../middlewares/authMiddleware');
const ctrl = require('../controllers/notificationController');

router.get('/', verifyToken, ctrl.listNotifications);
router.post('/read', verifyToken, ctrl.markRead);

module.exports = router;
