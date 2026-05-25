const Vehicle           = require('../models/Vehicle');
const TransglobeBooking = require('../models/TransglobeBooking');

// ─────────────────────────────────────────────────────────────────────────────
// PUBLIC APIs — No login required
// ─────────────────────────────────────────────────────────────────────────────

// ─── GET /api/transglobe/vehicles ────────────────────────────────────────────
// User sees list of all available vehicles
// Filter by type: ?type=car or ?type=bus or ?type=truck
// ─────────────────────────────────────────────────────────────────────────────
exports.listVehicles = async (req, res) => {
    try {
        const filter = {
            status:    'active',
            isEnabled: true
        };

        // Filter by vehicle type
        if (req.query.type && ['car', 'bus', 'truck'].includes(req.query.type)) {
            filter.vehicleType = req.query.type;
        }

        const vehicles = await Vehicle.find(filter)
            .populate('routes', 'name source destination stops distance estimatedDuration')
            .select('-documents -driverId -currentLocation')
            .sort({ createdAt: -1 });

        return res.status(200).json({
            success: true,
            total:   vehicles.length,
            data:    vehicles
        });

    } catch (error) {
        return res.status(500).json({
            success: false,
            message: error.message
        });
    }
};

// ─── GET /api/transglobe/vehicles/:id ────────────────────────────────────────
// User sees full details of a single vehicle
// ─────────────────────────────────────────────────────────────────────────────
exports.getVehicleDetail = async (req, res) => {
    try {
        const vehicle = await Vehicle.findOne({
            _id:       req.params.id,
            status:    'active',
            isEnabled: true
        }).populate('routes', 'name source destination stops distance estimatedDuration');

        if (!vehicle) {
            return res.status(404).json({
                success: false,
                message: 'Vehicle not found or not available.'
            });
        }

        return res.status(200).json({
            success: true,
            data:    vehicle
        });

    } catch (error) {
        return res.status(500).json({
            success: false,
            message: error.message
        });
    }
};

// ─────────────────────────────────────────────────────────────────────────────
// PROTECTED APIs — Login required
// ─────────────────────────────────────────────────────────────────────────────

// ─── POST /api/transglobe/bookings/create ────────────────────────────────────
// User creates a new transport booking
// ─────────────────────────────────────────────────────────────────────────────
exports.createBooking = async (req, res) => {
    try {
        const {
            vehicleId,
            pickupLocation,
            dropLocation,
            travelDate,
            travelTime,
            numberOfPassengers,
            purpose,
            specialInstructions,
            distance,
            paymentMethod
        } = req.body;

        // Validate required fields
        if (!vehicleId || !pickupLocation || !dropLocation || !travelDate || !travelTime) {
            return res.status(400).json({
                success: false,
                message: 'vehicleId, pickupLocation, dropLocation, travelDate and travelTime are required.'
            });
        }

        // Get user ID from token
        const userId = req.user?.id || req.user?.uid || req.user?._id;
        if (!userId) {
            return res.status(401).json({
                success: false,
                message: 'User not authenticated.'
            });
        }

        // Check vehicle exists and is available
        const vehicle = await Vehicle.findOne({
            _id:       vehicleId,
            status:    'active',
            isEnabled: true
        });

        if (!vehicle) {
            return res.status(404).json({
                success: false,
                message: 'Vehicle not found or not available for booking.'
            });
        }

        // Calculate estimated fare
        const distanceKm     = distance || 0;
        const pricePerKm     = vehicle.pricing?.pricePerKm || 0;
        const driverCharge   = vehicle.pricing?.driverCharge || 0;
        const convenienceCharge = vehicle.pricing?.convenienceCharges || 0;

        let estimatedFare = 0;
        if (vehicle.pricing?.isFixedPrice) {
            estimatedFare = vehicle.pricing.fixedPrice;
        } else {
            estimatedFare = (pricePerKm * distanceKm) + driverCharge + convenienceCharge;
        }

        // Create booking
        const booking = new TransglobeBooking({
            userId,
            vehicleId,
            vehicleType:        vehicle.vehicleType,
            pickupLocation,
            dropLocation,
            travelDate:         new Date(travelDate),
            travelTime,
            numberOfPassengers: numberOfPassengers || 1,
            purpose:            purpose            || '',
            specialInstructions: specialInstructions || '',
            distance:           distanceKm,
            estimatedFare,
            pricingBreakdown: {
                pricePerKm:           vehicle.pricing?.pricePerKm           || 0,
                driverCharge:         vehicle.pricing?.driverCharge         || 0,
                tollTax:              vehicle.pricing?.tollTax               || 0,
                nightCharges:         vehicle.pricing?.nightCharges          || 0,
                waitingCharges:       vehicle.pricing?.waitingCharges        || 0,
                parkingCharges:       vehicle.pricing?.parkingCharges        || 0,
                loadingUnloadingCharges: vehicle.pricing?.loadingUnloadingCharges || 0,
                convenienceCharges:   vehicle.pricing?.convenienceCharges    || 0,
                stateTax:             vehicle.pricing?.stateTax              || 0
            },
            paymentMethod: paymentMethod || 'cash',
            status:        'pending'
        });

        await booking.save();

        return res.status(201).json({
            success: true,
            message: 'Booking created successfully. Waiting for admin approval.',
            data: {
                bookingId:      booking._id,
                vehicleType:    booking.vehicleType,
                vehicleName:    vehicle.vehicleName,
                pickupLocation: booking.pickupLocation,
                dropLocation:   booking.dropLocation,
                travelDate:     booking.travelDate,
                travelTime:     booking.travelTime,
                estimatedFare:  booking.estimatedFare,
                status:         booking.status
            }
        });

    } catch (error) {
        console.error('[createBooking] Error:', error.message);
        return res.status(500).json({
            success: false,
            message: 'Server error.',
            error: error.message
        });
    }
};

// ─── GET /api/transglobe/bookings/my ─────────────────────────────────────────
// User sees their own booking history
// ─────────────────────────────────────────────────────────────────────────────
exports.getMyBookings = async (req, res) => {
    try {
        const userId = req.user?.id || req.user?.uid || req.user?._id;

        const bookings = await TransglobeBooking.find({ userId })
            .populate('vehicleId', 'vehicleName vehicleType photos numberPlate')
            .populate('driverId', 'name mobileNumber')
            .sort({ createdAt: -1 });

        return res.status(200).json({
            success: true,
            total:   bookings.length,
            data:    bookings
        });

    } catch (error) {
        return res.status(500).json({
            success: false,
            message: error.message
        });
    }
};

// ─── GET /api/transglobe/bookings/:id ────────────────────────────────────────
// User sees single booking detail
// ─────────────────────────────────────────────────────────────────────────────
exports.getBookingById = async (req, res) => {
    try {
        const userId  = req.user?.id || req.user?.uid || req.user?._id;

        const booking = await TransglobeBooking.findOne({
            _id:    req.params.id,
            userId          // user can only see their own booking
        })
            .populate('vehicleId', 'vehicleName vehicleType photos numberPlate brand model pricing')
            .populate('driverId', 'name mobileNumber photo vehicleModel vehicleNumberPlate');

        if (!booking) {
            return res.status(404).json({
                success: false,
                message: 'Booking not found.'
            });
        }

        return res.status(200).json({
            success: true,
            data:    booking
        });

    } catch (error) {
        return res.status(500).json({
            success: false,
            message: error.message
        });
    }
};

// ─── POST /api/transglobe/bookings/:id/cancel ────────────────────────────────
// User cancels their booking
// ─────────────────────────────────────────────────────────────────────────────
exports.cancelBooking = async (req, res) => {
    try {
        const userId  = req.user?.id || req.user?.uid || req.user?._id;
        const { cancelReason } = req.body;

        const booking = await TransglobeBooking.findOne({
            _id:    req.params.id,
            userId
        });

        if (!booking) {
            return res.status(404).json({
                success: false,
                message: 'Booking not found.'
            });
        }

        // Only allow cancel if not completed or already cancelled
        if (['completed', 'cancelled'].includes(booking.status)) {
            return res.status(400).json({
                success: false,
                message: `Cannot cancel. Booking is already ${booking.status}.`
            });
        }

        booking.status       = 'cancelled';
        booking.cancelReason = cancelReason || '';
        await booking.save();

        return res.status(200).json({
            success: true,
            message: 'Booking cancelled successfully.',
            data: {
                bookingId: booking._id,
                status:    booking.status
            }
        });

    } catch (error) {
        return res.status(500).json({
            success: false,
            message: error.message
        });
    }
};

// ─────────────────────────────────────────────────────────────────────────────
// ADMIN APIs — Admin manages bookings
// ─────────────────────────────────────────────────────────────────────────────

// ─── GET /api/admin/transglobe/bookings ──────────────────────────────────────
// Admin sees all transglobe bookings
// ─────────────────────────────────────────────────────────────────────────────
// exports.adminGetAllBookings = async (req, res) => {
//     try {
//         const filter = {};

//         if (req.query.status)      filter.status      = req.query.status;
//         if (req.query.vehicleType) filter.vehicleType = req.query.vehicleType;

//         const bookings = await TransglobeBooking.find(filter)
//             .populate('userId',    'name email mobileNumber companyName')
//             .populate('vehicleId', 'vehicleName vehicleType numberPlate')
//             .populate('driverId',  'name mobileNumber')
//             .sort({ createdAt: -1 });

//         return res.status(200).json({
//             success: true,
//             total:   bookings.length,
//             data:    bookings
//         });

//     } catch (error) {
//         return res.status(500).json({
//             success: false,
//             message: error.message
//         });
//     }
// };
exports.adminGetAllBookings = async (req, res) => {
    try {
        const filter = {};

        // Filter by status
        if (req.query.status)      filter.status      = req.query.status;

        // Filter by vehicle type
        if (req.query.vehicleType) filter.vehicleType = req.query.vehicleType;

        // ✅ NEW — Filter by date
        if (req.query.date) {
            const startOfDay = new Date(req.query.date);
            startOfDay.setHours(0, 0, 0, 0);

            const endOfDay = new Date(req.query.date);
            endOfDay.setHours(23, 59, 59, 999);

            filter.travelDate = {
                $gte: startOfDay,
                $lte: endOfDay
            };
        }

        // Filter by payment status
        if (req.query.paymentStatus) {
            filter.paymentStatus = req.query.paymentStatus;
        }

        const bookings = await TransglobeBooking.find(filter)
            .populate('userId',    'name email mobileNumber companyName')
            .populate('vehicleId', 'vehicleName vehicleType numberPlate')
            .populate('driverId',  'name mobileNumber')
            .sort({ createdAt: -1 });

        return res.status(200).json({
            success: true,
            total:   bookings.length,
            data:    bookings
        });

    } catch (error) {
        return res.status(500).json({
            success: false,
            message: error.message
        });
    }
};

// ─── PUT /api/admin/transglobe/bookings/:id/status ───────────────────────────
// Admin updates booking status
// ─────────────────────────────────────────────────────────────────────────────
exports.adminUpdateBookingStatus = async (req, res) => {
    try {
        const { status, driverId, adminNotes } = req.body;

        const allowed = ['pending','approved','assigned','in_progress','completed','cancelled'];
        if (!allowed.includes(status)) {
            return res.status(400).json({
                success: false,
                message: `Invalid status. Allowed: ${allowed.join(', ')}`
            });
        }

        const booking = await TransglobeBooking.findById(req.params.id);
        if (!booking) {
            return res.status(404).json({
                success: false,
                message: 'Booking not found.'
            });
        }

        booking.status = status;
        if (driverId)   booking.driverId   = driverId;
        if (adminNotes) booking.adminNotes = adminNotes;

        await booking.save();

        return res.status(200).json({
            success: true,
            message: `Booking status updated to ${status}.`,
            data:    booking
        });

    } catch (error) {
        return res.status(500).json({
            success: false,
            message: error.message
        });
    }
};

// ─── PUT /api/transglobe/admin/bookings/:id/payment ──────────────────────────
// Admin updates payment status of a booking
// ─────────────────────────────────────────────────────────────────────────────
exports.adminUpdatePaymentStatus = async (req, res) => {
    try {
        const { paymentStatus, paymentMethod } = req.body;

        // Validate
        if (!paymentStatus) {
            return res.status(400).json({
                success: false,
                message: 'paymentStatus is required.'
            });
        }

        if (!['unpaid', 'paid'].includes(paymentStatus)) {
            return res.status(400).json({
                success: false,
                message: 'paymentStatus must be unpaid or paid.'
            });
        }

        const booking = await TransglobeBooking.findById(req.params.id);

        if (!booking) {
            return res.status(404).json({
                success: false,
                message: 'Booking not found.'
            });
        }

        // Update payment status
        booking.paymentStatus = paymentStatus;
        if (paymentMethod) booking.paymentMethod = paymentMethod;

        // If paid — auto complete booking if in_progress
        if (paymentStatus === 'paid' && booking.status === 'in_progress') {
            booking.status = 'completed';
        }

        await booking.save();

        return res.status(200).json({
            success: true,
            message: `Payment status updated to ${paymentStatus}.`,
            data: {
                bookingId:     booking._id,
                paymentStatus: booking.paymentStatus,
                paymentMethod: booking.paymentMethod,
                status:        booking.status
            }
        });

    } catch (error) {
        return res.status(500).json({
            success: false,
            message: error.message
        });
    }
};