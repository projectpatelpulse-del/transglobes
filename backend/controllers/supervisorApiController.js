const mongoose = require('mongoose');
const LogisticsBooking = require('../models/LogisticsBooking');
const Driver = require('../models/Driver');
const Vehicle = require('../models/Vehicle');   //add Vehicle schemmea 
const LiveTracking = require('../models/LiveTracking'); // add for for live Tracking 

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

exports.updateBooking = async (req, res) => {
    try {
        const { bookingId } = req.params;
        const updates = req.body;
        
        const booking = await LogisticsBooking.findByIdAndUpdate(bookingId, updates, { new: true });
        if (!booking) return res.status(404).json({ success: false, message: 'Booking not found.' });
        
        return res.json({ success: true, message: 'Booking updated successfully.', booking });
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


// 1️⃣ Driver Status Overview API in Dasboard
exports.driverStatusOverview = async (req, res) => {
    try {

        const available = await Driver.countDocuments({
            isOnline: true,
            status: 'active'
        });

        const offline = await Driver.countDocuments({
            isOnline: false,
            status: 'active'
        });

        const suspended = await Driver.countDocuments({
            status: 'suspended'
        });

        const pending = await Driver.countDocuments({
            status: 'pending'
        });

        return res.status(200).json({
            success: true,
            data: {
                available,
                offline,
                suspended,
                pending
            }
        });

    } catch (error) {
        return res.status(500).json({
            success: false,
            message: error.message
        });
    }
};

// 2️⃣ Weekly Trip Graph API in Dasboard
exports.weeklyStats = async (req, res) => {
    try {

        const last7Days = new Date();
        last7Days.setDate(last7Days.getDate() - 7);

        const stats = await LogisticsBooking.aggregate([
            {
                $match: {
                    createdAt: { $gte: last7Days }
                }
            },
            {
                $group: {
                    _id: {
                        $dayOfWeek: "$createdAt"
                    },
                    trips: { $sum: 1 }
                }
            },
            {
                $sort: { _id: 1 }
            }
        ]);

        const daysMap = {
            1: 'Sun',
            2: 'Mon',
            3: 'Tue',
            4: 'Wed',
            5: 'Thu',
            6: 'Fri',
            7: 'Sat'
        };

        const formatted = stats.map(item => ({
            day: daysMap[item._id],
            trips: item.trips
        }));

        return res.status(200).json({
            success: true,
            data: formatted
        });

    } catch (error) {
        return res.status(500).json({
            success: false,
            message: error.message
        });
    }
};

/*********************************************************now API for Fleet**************************************************/ 

// 1 Get Fleet Vehicles API
exports.getFleetVehicles = async (req, res) => {
    try {

        const vehicles = await Vehicle.find()
            .populate('driverId', 'name email mobileNumber')
            .populate('categoryId', 'name');

        return res.status(200).json({
            success: true,
            total: vehicles.length,
            vehicles
        });

    } catch (error) {
        return res.status(500).json({
            success: false,
            message: error.message
        });
    }
};

// 2 Add Vehicle API
exports.addVehicle = async (req, res) => {
    try {
        const { driverId, categoryId, make, model, year, vin, numberPlate, status } = req.body;

        if (!numberPlate) {
            return res.status(400).json({ success: false, message: 'Number Plate is required' });
        }

        let catId = categoryId;
        if (!catId) {
            const vehicleType = (req.body.type || 'cab').toLowerCase();
            const ServiceCategory = require('../models/ServiceCategory');
            const category = await ServiceCategory.findOne({ type: vehicleType });
            if (category) {
                catId = category._id;
            } else {
                const fallback = await ServiceCategory.findOne();
                if (fallback) catId = fallback._id;
                else return res.status(400).json({ success: false, message: 'No service categories found. Please create one first.' });
            }
        }

        const existingVehicle = await Vehicle.findOne({ numberPlate });

        if (existingVehicle) {
            return res.status(400).json({
                success: false,
                message: 'Vehicle already exists'
            });
        }

        let finalStatus = status || 'inactive';
        if (finalStatus === 'expired') finalStatus = 'inactive';

        const vehicle = await Vehicle.create({
            driverId: driverId || null,
            categoryId: catId,
            make,
            model,
            year,
            vin,
            numberPlate,
            status: finalStatus
        });

        return res.status(201).json({
            success: true,
            message: 'Vehicle added successfully',
            vehicle
        });

    } catch (error) {
        return res.status(500).json({
            success: false,
            message: error.message
        });
    }
};

// 3) Update Vechile Status Api  
exports.updateVehicleStatus = async (req, res) => {
    try {

        const { status } = req.body;

        const vehicle = await Vehicle.findByIdAndUpdate(
            req.params.id,
            { status },
            { new: true }
        );

        if (!vehicle) {
            return res.status(404).json({
                success: false,
                message: 'Vehicle not found'
            });
        }

        return res.status(200).json({
            success: true,
            message: 'Vehicle status updated',
            vehicle
        });

    } catch (error) {
        return res.status(500).json({
            success: false,
            message: error.message
        });
    }
};


// 4) Vehicle Location API/ 

exports.getVehicleLocation = async (req, res) => {
    try {

        const vehicle = await Vehicle.findById(req.params.id);

        if (!vehicle) {
            return res.status(404).json({
                success: false,
                message: 'Vehicle not found'
            });
        }

        return res.status(200).json({
            success: true,
            location: vehicle.currentLocation
        });

    } catch (error) {
        return res.status(500).json({
            success: false,
            message: error.message
        });
    }
};


/*********************************************************** working For Live Tacking in in supervisor paneel**********************************/


//1) Create Update Driver Location API
 exports.updateLiveLocation = async (req, res) => {

    try {

        const {
            bookingId,
            driverId,
            latitude,
            longitude,
            heading,
            speed,
            status
        } = req.body;

        if (!bookingId || !driverId || !latitude || !longitude) {
            return res.status(400).json({
                success: false,
                message: 'bookingId, driverId, latitude, longitude required'
            });
        }

        const booking = await LogisticsBooking.findById(bookingId);

        if (!booking) {
            return res.status(404).json({
                success: false,
                message: 'Booking not found'
            });
        }

        const driver = await Driver.findById(driverId);

        if (!driver) {
            return res.status(404).json({
                success: false,
                message: 'Driver not found'
            });
        }

        const tracking = await LiveTracking.findOneAndUpdate(
            { bookingId },

            {
                bookingId,
                driverId,
                latitude,
                longitude,
                heading,
                speed,
                status,
                lastUpdated: new Date()
            },

            {
                upsert: true,
                new: true
            }
        );

        // SOCKET EMIT
        if (req.io) {

            req.io.to(`tracking_${bookingId}`).emit('fleet_location_updated', {
                bookingId,
                driverId,
                latitude,
                longitude,
                heading,
                speed,
                status,
                updatedAt: new Date()
            });

        }

        res.status(200).json({
            success: true,
            message: 'Live location updated',
            data: tracking
        });

    } catch (error) {

        console.error('Update Live Location Error:', error);

        res.status(500).json({
            success: false,
            message: error.message
        });
    }
};


// 2)Get All Live Vehicles API

exports.getLiveFleet = async (req, res) => {

    try {

        const fleet = await LiveTracking.find()

            .populate(
                'driverId',
                'name mobileNumber vehicleModel vehicleNumberPlate isOnline'
            )

            .populate(
                'bookingId',
                'pickup dropoff status totalPrice'
            )

            .sort({ updatedAt: -1 });

        res.status(200).json({
            success: true,
            total: fleet.length,
            data: fleet
        });

    } catch (error) {

        console.error('Get Live Fleet Error:', error);

        res.status(500).json({
            success: false,
            message: error.message
        });
    }
};

// 3)Get Single Shipment Tracking

exports.getShipmentTracking = async (req, res) => {

    try {

        const { bookingId } = req.params;

        const tracking = await LiveTracking.findOne({ bookingId })

            .populate(
                'driverId',
                'name mobileNumber vehicleModel vehicleNumberPlate'
            )

            .populate(
                'bookingId'
            );

        if (!tracking) {

            return res.status(404).json({
                success: false,
                message: 'Tracking data not found'
            });
        }

        res.status(200).json({
            success: true,
            data: tracking
        });

    } catch (error) {

        console.error('Shipment Tracking Error:', error);

        res.status(500).json({
            success: false,
            message: error.message
        });
    }
};

// 4)Get Active Shipments
exports.getActiveShipments = async (req, res) => {

    try {

        const shipments = await LogisticsBooking.find({
            status: {
                $in: ['confirmed', 'processing', 'in_transit']
            }
        })

        .populate(
            'driverId',
            'name mobileNumber vehicleModel vehicleNumberPlate'
        )

        .sort({ createdAt: -1 });

        res.status(200).json({
            success: true,
            total: shipments.length,
            data: shipments
        });

    } catch (error) {

        console.error('Active Shipments Error:', error);

        res.status(500).json({
            success: false,
            message: error.message
        });
    }
};