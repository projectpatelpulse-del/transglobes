const Driver = require('../models/Driver');
const { notifyAllDrivers } = require('./notificationService');

/**
 * Emit new_ride to every online driver's socket room (+ optional FCM).
 */
async function broadcastNewRideToOnlineDrivers(io, socketData, options = {}) {
    if (!io || !socketData) {
        return { sent: 0 };
    }

    const onlineDrivers = await Driver.find({ isOnline: true }).select('_id uid name').lean();
    if (!onlineDrivers.length) {
        console.log('[DISPATCH] No online drivers to notify');
        return { sent: 0 };
    }

    onlineDrivers.forEach((driver) => {
        const roomId = driver._id.toString();
        io.to(roomId).emit('new_ride', socketData);
        if (driver.uid) {
            io.to(driver.uid).emit('new_ride', socketData);
        }
    });

    if (options.push !== false) {
        const label = socketData.type === 'CAB' || socketData.type === 'RETAIL'
            ? 'New cab ride'
            : (socketData.type === 'SHUTTLE' ? 'New shuttle job' : 'New logistics job');
        await notifyAllDrivers({
            title: options.pushTitle || label,
            body: options.pushBody || `${socketData.pick || 'Pickup'} → ${socketData.drop || 'Drop'}`,
            data: {
                rideId: String(socketData.id || ''),
                type: String(socketData.type || 'CAB'),
                bookingCategory: String(socketData.bookingCategory || socketData.type || ''),
            },
        });
    }

    console.log(`[DISPATCH] new_ride sent to ${onlineDrivers.length} online driver(s) (${socketData.type})`);
    return { sent: onlineDrivers.length };
}

/** Admin + supervisor dashboards only — never drivers. */
function notifyAdminAndSupervisor(io, socketData) {
    if (!io || !socketData) return;
    io.emit('admin_new_booking', socketData);
    io.emit('supervisor_new_booking', socketData);
}

/**
 * Logistics / shuttle: drivers only after roadmap is approved (or explicit pending_for_driver).
 */
function canDispatchToDrivers(booking) {
    if (!booking) return false;
    const status = String(booking.status || '').toLowerCase();
    const roadmap = String(booking.roadmapStatus || '').toLowerCase();
    if (roadmap && roadmap !== 'approved' && status !== 'pending_for_driver') {
        return false;
    }
    return status === 'pending_for_driver' || roadmap === 'approved';
}

module.exports = {
    broadcastNewRideToOnlineDrivers,
    notifyAdminAndSupervisor,
    canDispatchToDrivers,
};
