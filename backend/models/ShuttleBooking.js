const mongoose = require('mongoose');

const shuttleBookingSchema = new mongoose.Schema({
    userId: { type: String, required: true, index: true },
    routeId: { type: mongoose.Schema.Types.ObjectId, ref: 'ShuttleRoute', required: true },
    departureTime: { type: String, required: true },
    date: { type: String, required: true },
    seatCount: { type: Number, required: true, min: 1 },
    paymentMethod: { type: String, enum: ['upi', 'card', 'wallet', 'cash'], default: 'upi' },
    totalPrice: { type: Number, default: 0 },
    status: {
        type: String,
        enum: ['booked', 'cancelled', 'completed'],
        default: 'booked',
    },
    currentLocation: {
        lat: Number,
        lng: Number,
        updatedAt: Date,
    },
}, { timestamps: true });

module.exports = mongoose.model('ShuttleBooking', shuttleBookingSchema);
