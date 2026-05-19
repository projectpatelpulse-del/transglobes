import 'package:flutter/foundation.dart';
import '../core/repositories/supervisor_repository.dart';

class SupervisorDataProvider with ChangeNotifier {
  final SupervisorRepository _repo = SupervisorRepository();
  
  bool _isLoading = false;
  String? _error;
  
  List<dynamic> _queue = [];
  List<dynamic> _activeShipments = [];
  List<dynamic> _availableDrivers = [];
  List<dynamic> _fleet = [];
  List<dynamic> _liveFleet = [];
  dynamic _currentShipmentTracking;
  dynamic _currentRoadmap;

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<dynamic> get queue => _queue;
  List<dynamic> get activeShipments => _activeShipments;
  List<dynamic> get availableDrivers => _availableDrivers;
  List<dynamic> get fleet => _fleet;
  List<dynamic> get liveFleet => _liveFleet;
  dynamic get currentShipmentTracking => _currentShipmentTracking;
  dynamic get currentRoadmap => _currentRoadmap;

  Future<void> fetchQueue({String? origin, String? destination, String? mode, String? urgency}) async {
    _isLoading = true;
    notifyListeners();
    try {
      final data = await _repo.getQueue(filters: {
        if (origin != null) 'origin': origin,
        if (destination != null) 'destination': destination,
        if (mode != null) 'mode': mode,
        if (urgency != null) 'urgency': urgency,
      });
      if (data['success'] == true) {
        _queue = data['bookings'] ?? [];
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> claimBooking(String bookingId) async {
    try {
      final data = await _repo.claimBooking(bookingId);
      return data['success'] == true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  Future<bool> updateBooking(String bookingId, Map<String, dynamic> data) async {
    try {
      final response = await _repo.updateBooking(bookingId, data);
      return response['success'] == true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  Future<void> fetchActiveShipments() async {
    _isLoading = true;
    notifyListeners();
    try {
      final data = await _repo.getActiveShipments();
      if (data['success'] == true) {
        _activeShipments = data['shipments'] ?? [];
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAvailableDrivers({String? vehicleType}) async {
    try {
      final data = await _repo.getAvailableDrivers(vehicleType: vehicleType);
      if (data['success'] == true) {
        _availableDrivers = data['drivers'] ?? [];
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
    }
  }

  Future<void> fetchFleet() async {
    _isLoading = true;
    notifyListeners();
    try {
      final data = await _repo.getFleet();
      if (data['success'] == true) {
        _fleet = data['vehicles'] ?? [];
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addVehicle(Map<String, dynamic> data) async {
    try {
      final responseData = await _repo.addVehicle(data);
      if (responseData['success'] == true) {
        await fetchFleet(); // Refresh the list
        return true;
      }
      return false;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  Future<bool> createRoadmap(String bookingId, List<Map<String, dynamic>> segments, double totalPrice) async {
    try {
      final data = await _repo.createRoadmap(bookingId, segments, totalPrice);
      return data['success'] == true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  Future<void> fetchLiveFleet() async {
    _isLoading = true;
    notifyListeners();
    try {
      final data = await _repo.getLiveFleet();
      if (data['success'] == true) {
        _liveFleet = data['data'] ?? [];
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchShipmentTracking(String bookingId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final data = await _repo.getShipmentTracking(bookingId);
      if (data['success'] == true) {
        _currentShipmentTracking = data['data'];
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateLiveLocation(Map<String, dynamic> data) async {
    try {
      final responseData = await _repo.updateLiveLocation(data);
      return responseData['success'] == true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }
}
