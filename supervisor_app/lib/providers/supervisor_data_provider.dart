import 'package:flutter/foundation.dart';
import '../core/repositories/supervisor_repository.dart';

class SupervisorDataProvider with ChangeNotifier {
  final SupervisorRepository _repo = SupervisorRepository();
  
  bool _isLoading = false;
  String? _error;
  
  List<dynamic> _queue = [];
  List<dynamic> _activeShipments = [];
  List<dynamic> _availableDrivers = [];
  dynamic _currentRoadmap;

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<dynamic> get queue => _queue;
  List<dynamic> get activeShipments => _activeShipments;
  List<dynamic> get availableDrivers => _availableDrivers;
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

  Future<bool> createRoadmap(String bookingId, List<Map<String, dynamic>> segments, double totalPrice) async {
    try {
      final data = await _repo.createRoadmap(bookingId, segments, totalPrice);
      return data['success'] == true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }
}
