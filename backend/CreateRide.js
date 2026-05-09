const mongoose = require('mongoose');
require('dotenv').config();

mongoose.connect(process.env.MONGODB_URI).then(async () => {
    const History = require('./models/History');
    const User = require('./models/User');
    
    const user = await User.findById('69ae91337eb6328d6e0de042');
    
    const ride = await History.create({
        userId: user._id,
        mobileNumber: user.mobileNumber,
        locations: [
            { 
                type: 'pickup', 
                address: 'Noida Sector 18', 
                latitude: 28.5119, 
                longitude: 77.3656 
            },
            { 
                type: 'dropoff', 
                address: 'Connaught Place', 
                latitude: 28.6315, 
                longitude: 77.2167 
            }
        ],
        rideMode: 'bike',
        fare: 200,
        status: 'pending',
        paymentMode: 'cash'
    });
    
    console.log('✅ New Ride ID:', ride._id.toString());
    process.exit();
    
});