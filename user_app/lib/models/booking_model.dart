import 'ride_model.dart';

class BookingModel {
  final String bookingId;
  final String type;
  final String status;
  final double? fare;
  final double? estimatedFare;
  final double? estimatedCost;
  final LocationData? pickupLocation;
  final LocationData? dropLocation;
  final DriverData? driver;
  final PackageDetails? packageDetails;
  final String? vehicleType;
  final DateTime? scheduledTime;
  final String? date;
  final List<LogisticsSegment> segments;

  BookingModel({
    required this.bookingId,
    required this.type,
    required this.status,
    this.fare,
    this.estimatedFare,
    this.estimatedCost,
    this.pickupLocation,
    this.dropLocation,
    this.driver,
    this.packageDetails,
    this.vehicleType,
    this.scheduledTime,
    this.date,
    this.segments = const [],
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      bookingId: json['bookingId'] ?? json['_id'] ?? '',
      type: json['type'] ?? '',
      status: json['status'] ?? '',
      fare: (json['fare'] ?? json['totalFare'] ?? json['totalPrice'])?.toDouble(),
      estimatedFare: json['estimatedFare']?.toDouble(),
      estimatedCost: json['estimatedCost']?.toDouble(),
      pickupLocation: json['pickupLocation'] != null
          ? LocationData.fromJson(json['pickupLocation'])
          : null,
      dropLocation: json['dropLocation'] != null
          ? LocationData.fromJson(json['dropLocation'])
          : null,
      driver: json['driver'] != null ? DriverData.fromJson(json['driver']) : null,
      packageDetails: json['packageDetails'] != null
          ? PackageDetails.fromJson(json['packageDetails'])
          : null,
      vehicleType: json['vehicleType'],
      scheduledTime: json['scheduledTime'] != null
          ? DateTime.tryParse(json['scheduledTime'])
          : null,
      date: json['date'],
      segments: (json['segments'] as List?)
              ?.map((s) => LogisticsSegment.fromJson(s))
              .toList() ??
          [],
    );
  }
}

class LocationData {
  final double lat;
  final double lng;

  LocationData({required this.lat, required this.lng});

  factory LocationData.fromJson(Map<String, dynamic> json) {
    return LocationData(
      lat: (json['lat'] ?? 0.0).toDouble(),
      lng: (json['lng'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {'lat': lat, 'lng': lng};
}

class DriverData {
  final String name;
  final String? vehicle;
  final String? phone;

  DriverData({required this.name, this.vehicle, this.phone});

  factory DriverData.fromJson(Map<String, dynamic> json) {
    return DriverData(
      name: json['name'] ?? '',
      vehicle: json['vehicle'],
      phone: json['phone'],
    );
  }
}

class PackageDetails {
  final double weight;
  final String description;

  PackageDetails({required this.weight, required this.description});

  factory PackageDetails.fromJson(Map<String, dynamic> json) {
    return PackageDetails(
      weight: (json['weight'] ?? 0.0).toDouble(),
      description: json['description'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'weight': weight,
        'description': description,
      };
}
