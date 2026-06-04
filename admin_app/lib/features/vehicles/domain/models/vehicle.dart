import 'package:equatable/equatable.dart';

enum VehicleStatus { active, inactive, maintenance, expired }

enum VehicleType { car, truck, bus }

class Vehicle extends Equatable {
  final String id;
  final String name;
  final String vin;
  final String plateNumber;
  final VehicleType type;
  final VehicleStatus status;
  final String imageUrl;
  final DateTime insuranceExpiry;
  final int? mileage;
  final double? batteryLevel;
  final bool needsInspection;
  final String brand;
  final String model;
  final String year;
  final double truckLoadCapacity;
  final double pricePerKm;
  final double loadingUnloadingCharges;

  const Vehicle({
    required this.id,
    required this.name,
    required this.vin,
    required this.plateNumber,
    required this.type,
    required this.status,
    required this.imageUrl,
    required this.insuranceExpiry,
    this.mileage,
    this.batteryLevel,
    this.needsInspection = false,
    this.brand = '',
    this.model = '',
    this.year = '',
    this.truckLoadCapacity = 0.0,
    this.pricePerKm = 0.0,
    this.loadingUnloadingCharges = 0.0,
  });

  factory Vehicle.fromMap(Map<String, dynamic> map) {
    final status = _parseStatus(map['status']);
    
    // Calculate if inspection is needed
    bool needsInsp = map['needsInspection'] ?? false;
    if (status == VehicleStatus.maintenance || status == VehicleStatus.expired) {
      needsInsp = true;
    }
    
    // Check if documents are unverified (if present in map)
    final docs = map['documents'];
    if (docs != null) {
      bool rcVerified = docs['rc']?['verified'] ?? true;
      bool insVerified = docs['insurance']?['verified'] ?? true;
      if (!rcVerified || !insVerified) {
        needsInsp = true;
      }
    }

    final pricing = map['pricing'] ?? {};
    final pricePerKm = (pricing['pricePerKm'] ?? 0).toDouble();
    final loadingUnloadingCharges = (pricing['loadingUnloadingCharges'] ?? 0).toDouble();
    final brand = map['brand'] ?? '';
    final model = map['model'] ?? '';
    final year = map['year']?.toString() ?? '';
    final truckLoadCapacity = (map['truckLoadCapacity'] ?? 0).toDouble();

    return Vehicle(
      id: map['_id']?.toString() ?? map['uid']?.toString() ?? '',
      name: map['vehicleName'] ?? map['vehicleModel'] ?? map['model'] ?? map['name'] ?? 'Unknown Vehicle',
      vin: map['vin'] ?? map['chassisNumber'] ?? 'N/A',
      plateNumber: map['numberPlate'] ?? map['vehicleNumberPlate'] ?? map['plateNumber'] ?? 'N/A',
      type: _parseType(map['vehicleType'] ?? map['categoryName'] ?? map['type']),
      status: status,
      imageUrl: map['vehicleImage'] ?? map['imageUrl'] ?? 'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?w=500&q=80',
      insuranceExpiry: map['insuranceExpiry'] != null 
          ? DateTime.tryParse(map['insuranceExpiry'].toString()) ?? DateTime.now() 
          : DateTime.now(),
      mileage: map['mileage'] != null ? (map['mileage'] as num).toInt() : null,
      batteryLevel: map['batteryLevel'] != null ? (map['batteryLevel'] as num).toDouble() : null,
      needsInspection: needsInsp,
      brand: brand,
      model: model,
      year: year,
      truckLoadCapacity: truckLoadCapacity,
      pricePerKm: pricePerKm,
      loadingUnloadingCharges: loadingUnloadingCharges,
    );
  }

  static VehicleType _parseType(dynamic type) {
    final t = type?.toString().toLowerCase();
    if (t == 'truck') return VehicleType.truck;
    if (t == 'bus') return VehicleType.bus;
    return VehicleType.car;
  }

  static VehicleStatus _parseStatus(dynamic status) {
    final s = status?.toString().toLowerCase();
    if (s == 'inactive') return VehicleStatus.inactive;
    if (s == 'maintenance') return VehicleStatus.maintenance;
    if (s == 'expired') return VehicleStatus.expired;
    return VehicleStatus.active;
  }

  @override
  List<Object?> get props => [
        id,
        name,
        vin,
        plateNumber,
        type,
        status,
        imageUrl,
        insuranceExpiry,
        mileage,
        batteryLevel,
        needsInspection,
        brand,
        model,
        year,
        truckLoadCapacity,
        pricePerKm,
        loadingUnloadingCharges,
      ];
}
