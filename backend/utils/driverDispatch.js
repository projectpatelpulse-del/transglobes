const Driver = require('../models/Driver');
const { notifyAllDrivers } = require('./notificationService');

/**
 * Emit new_ride to every online driver's socket room (+ optional FCM).
 */
async function broadcastNewRideToOnlineDrivers(io, socketData, options = {}) {
    if (!io || !socketData) {
        return { sent: 0 };
    }

    // Determine target online drivers. If routeId is present, restrict to drivers assigned to vehicles running on this route.
    const routeId = socketData.routeId || options.routeId;
    let onlineDrivers;

    if (routeId) {
        const Vehicle = require('../models/Vehicle');
        const vehicles = await Vehicle.find({ routes: routeId }).select('driverId').lean();
        const driverIds = vehicles.map(v => v.driverId?.toString()).filter(Boolean);
        onlineDrivers = await Driver.find({
            isOnline: true,
            _id: { $in: driverIds }
        }).select('_id uid name fcmToken').lean();
    } else {
        onlineDrivers = await Driver.find({ isOnline: true }).select('_id uid name fcmToken').lean();
    }

    if (!onlineDrivers.length) {
        console.log(`[DISPATCH] No online drivers to notify for route: ${routeId || 'all'}`);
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
        
        const tokens = onlineDrivers.map(d => d.fcmToken).filter(t => t);
        if (tokens.length > 0) {
            const { sendPushNotification } = require('./notificationService');
            await sendPushNotification(tokens, {
                title: options.pushTitle || label,
                body: options.pushBody || `${socketData.pick || 'Pickup'} → ${socketData.drop || 'Drop'}`,
                data: {
                    rideId: String(socketData.id || ''),
                    type: String(socketData.type || 'CAB'),
                    bookingCategory: String(socketData.bookingCategory || socketData.type || ''),
                },
            });
        }
    }

    console.log(`[DISPATCH] new_ride sent to ${onlineDrivers.length} online driver(s) (${socketData.type}) for route: ${routeId || 'all'}`);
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
