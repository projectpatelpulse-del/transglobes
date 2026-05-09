const mongoose = require('mongoose');
const LogisticsBooking = require('../models/LogisticsBooking');
const Driver = require('../models/Driver');

exports.queue = async (req, res) => {
    try {
        const { origin, destination, urgency, mode, page = 1, limit = 20 } = req.query;
        const filter = { status: { $in: ['pending', 'claimed'] } };
        if (origin) filter['pickup.address'] = new RegExp(origin, 'i');
        if (destination) filter['dropoff.address'] = new RegExp(destination, 'i');
        if (mode) filter.vehicleType = new RegExp(mode, 'i');
        if (urgency) filter.deliveryUrgency = urgency;

        const skip = (Number(page) - 1) * Number(limit);
        const [bookings, total] = await Promise.all([
            LogisticsBooking.find(filter).sort({ createdAt: 1 }).skip(skip).limit(Number(limit)),
            LogisticsBooking.countDocuments(filter),
        ]);
        return res.json({ success: true, bookings, total, page: Number(page), limit: Number(limit) });
    } catch (err) {
        return res.status(500).json({ success: false, message: err.message });
    }
};

exports.claimBooking = async (req, res) => {
    try {
        const actorId = req.user?.adminId || req.user?.id;
        const update = { status: 'claimed', claimedAt: new Date() };
        if (mongoose.Types.ObjectId.isValid(String(actorId || ''))) update.claimedBy = actorId;

        const booking = await LogisticsBooking.findOneAndUpdate(
            { _id: req.params.bookingId, status: 'pending' },
            update,
            { new: true }
        );
        if (!booking) return res.status(404).json({ success: false, message: 'Pending booking not found.' });
        return res.json({ success: true, message: 'Booking claimed successfully.', bookingId: booking._id });
    } catch (err) {
        return res.status(500).json({ success: false, message: err.message });
    }
};

exports.createRoadmap = async (req, res) => {
    try {
        const { bookingId, segments = [], totalPrice } = req.body;
        const booking = await LogisticsBooking.findByIdAndUpdate(
            bookingId,
            { segments, totalPrice, status: 'processing', roadmapStatus: 'draft' },
            { new: true }
        );
        if (!booking) return res.status(404).json({ success: false, message: 'Booking not found.' });
        return res.status(201).json({ success: true, message: 'Roadmap created.', roadmap: booking });
    } catch (err) {
        return res.status(500).json({ success: false, message: err.message });
    }
};

exports.getRoadmap = async (req, res) => {
    try {
        const booking = await LogisticsBooking.findById(req.params.roadmapId).populate('driverId segments.driverId');
        if (!booking) return res.status(404).json({ success: false, message: 'Roadmap not found.' });
        return res.json({ success: true, roadmap: booking });
    } catch (err) {
        return res.status(500).json({ success: false, message: err.message });
    }
};

exports.addSegment = async (req, res) => {
    try {
        const booking = await LogisticsBooking.findByIdAndUpdate(req.params.roadmapId, { $push: { segments: req.body } }, { new: true });
        if (!booking) return res.status(404).json({ success: false, message: 'Roadmap not found.' });
        return res.status(201).json({ success: true, roadmap: booking });
    } catch (err) {
        return res.status(500).json({ success: false, message: err.message });
    }
};

exports.updateSegment = async (req, res) => {
    try {
        const booking = await LogisticsBooking.findOneAndUpdate(
            { _id: req.params.roadmapId, 'segments._id': req.params.segId },
            { $set: Object.fromEntries(Object.entries(req.body).map(([key, value]) => [`segments.$.${key}`, value])) },
            { new: true }
        );
        if (!booking) return res.status(404).json({ success: false, message: 'Segment not found.' });
        return res.json({ success: true, roadmap: booking });
    } catch (err) {
        return res.status(500).json({ success: false, message: err.message });
    }
};

exports.deleteSegment = async (req, res) => {
    try {
        const booking = await LogisticsBooking.findByIdAndUpdate(req.params.roadmapId, { $pull: { segments: { _id: req.params.segId } } }, { new: true });
        if (!booking) return res.status(404).json({ success: false, message: 'Roadmap not found.' });
        return res.json({ success: true, roadmap: booking });
    } catch (err) {
        return res.status(500).json({ success: false, message: err.message });
    }
};

exports.approveRoadmap = async (req, res) => {
    try {
        const booking = await LogisticsBooking.findByIdAndUpdate(req.params.roadmapId, { roadmapStatus: 'approved', status: 'processing' }, { new: true });
        if (!booking) return res.status(404).json({ success: false, message: 'Roadmap not found.' });
        return res.json({ success: true, message: 'Roadmap approved and user notified.', roadmap: booking });
    } catch (err) {
        return res.status(500).json({ success: false, message: err.message });
    }
};

exports.adjustPricing = async (req, res) => {
    try {
        const booking = await LogisticsBooking.findByIdAndUpdate(req.params.roadmapId, { totalPrice: req.body.totalPrice }, { new: true });
        if (!booking) return res.status(404).json({ success: false, message: 'Roadmap not found.' });
        return res.json({ success: true, roadmap: booking });
    } catch (err) {
        return res.status(500).json({ success: false, message: err.message });
    }
};

exports.availableDrivers = async (req, res) => {
    try {
        const { vehicleType, limit = 30 } = req.query;
        const filter = { isOnline: true, status: 'active' };
        if (vehicleType) filter.vehicleModel = new RegExp(vehicleType, 'i');
        const drivers = await Driver.find(filter).limit(Number(limit)).select('-password');
        return res.json({ success: true, drivers });
    } catch (err) {
        return res.status(500).json({ success: false, message: err.message });
    }
};

exports.activeShipments = async (_req, res) => {
    try {
        const shipments = await LogisticsBooking.find({ status: { $in: ['processing', 'confirmed', 'in_transit'] } }).sort({ updatedAt: -1 });
        return res.json({ success: true, shipments });
    } catch (err) {
        return res.status(500).json({ success: false, message: err.message });
    }
};
