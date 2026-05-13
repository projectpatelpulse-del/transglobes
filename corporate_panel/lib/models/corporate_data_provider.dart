import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/corporate_auth_provider.dart';

class CorporateDashboardStats {
  final int totalBookings;
  final int activeEmployees;
  final double creditUsed;
  final double creditLimit;
  final int pendingInvoices;

  CorporateDashboardStats({
    required this.totalBookings,
    required this.activeEmployees,
    required this.creditUsed,
    required this.creditLimit,
    required this.pendingInvoices,
  });

  factory CorporateDashboardStats.fromMap(Map<String, dynamic> map) {
    return CorporateDashboardStats(
      totalBookings: map['total_bookings'] ?? 0,
      activeEmployees: map['active_employees'] ?? 0,
      creditUsed: (map['credit_used'] ?? 0).toDouble(),
      creditLimit: (map['credit_limit'] ?? 0).toDouble(),
      pendingInvoices: map['pending_invoices'] ?? 0,
    );
  }
}

class CorporateEmployee {
  final String id;
  final String name;
  final String email;
  final String department;
  final String status;

  CorporateEmployee({
    required this.id,
    required this.name,
    required this.email,
    required this.department,
    required this.status,
  });

  factory CorporateEmployee.fromMap(Map<String, dynamic> map) {
    return CorporateEmployee(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      department: map['department'] ?? '',
      status: map['status'] ?? 'active',
    );
  }
}

class CreditStatus {
  final double creditLimit;
  final double creditUsed;
  final double creditRemaining;
  final double usagePercentage;
  final DateTime lastUpdated;

  CreditStatus({
    required this.creditLimit,
    required this.creditUsed,
    required this.creditRemaining,
    required this.usagePercentage,
    required this.lastUpdated,
  });

  factory CreditStatus.fromMap(Map<String, dynamic> map) {
    return CreditStatus(
      creditLimit: (map['credit_limit'] ?? 0).toDouble(),
      creditUsed: (map['credit_used'] ?? 0).toDouble(),
      creditRemaining: (map['credit_remaining'] ?? 0).toDouble(),
      usagePercentage: (map['usage_percentage'] ?? 0).toDouble(),
      lastUpdated: DateTime.tryParse(map['last_updated'] ?? '') ?? DateTime.now(),
    );
  }
}

class CorporateDataProvider with ChangeNotifier {
  final String baseUrl = 'https://api.transgloble.com/api/';
  
  bool _isLoading = false;
  String? _error;
  
  CorporateDashboardStats? _stats;
  List<CorporateEmployee> _employees = [];
  CreditStatus? _creditStatus;
  
  bool get isLoading => _isLoading;
  String? get error => _error;
  CorporateDashboardStats? get stats => _stats;
  List<CorporateEmployee> get employees => _employees;
  CreditStatus? get creditStatus => _creditStatus;

  Map<String, String> _getHeaders(String token) => {
    'Authorization': 'Bearer $token',
    'Content-Type': 'application/json',
  };

  Future<void> fetchDashboard(String token) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await http.get(
        Uri.parse('${baseUrl}corporate/dashboard'),
        headers: _getHeaders(token),
      );
      if (response.statusCode == 200) {
        _stats = CorporateDashboardStats.fromMap(json.decode(response.body));
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchEmployees(String token) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await http.get(
        Uri.parse('${baseUrl}corporate/employees'),
        headers: _getHeaders(token),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _employees = (data['employees'] as List)
            .map((e) => CorporateEmployee.fromMap(e))
            .toList();
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateProfile(String token, Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await http.put(
        Uri.parse('${baseUrl}corporate/profile'),
        headers: _getHeaders(token),
        body: json.encode(data),
      );
      return response.statusCode == 200;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchCreditStatus(String token) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await http.get(
        Uri.parse('${baseUrl}corporate/credit-status'),
        headers: _getHeaders(token),
      );
      if (response.statusCode == 200) {
        _creditStatus = CreditStatus.fromMap(json.decode(response.body));
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> requestCreditLimitIncrease(String token, double requestedLimit, String reason) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await http.put(
        Uri.parse('${baseUrl}corporate/credit-limit'),
        headers: _getHeaders(token),
        body: json.encode({
          'requested_limit': requestedLimit,
          'reason': reason,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> generateInvoice(String token, String month, String format) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await http.post(
        Uri.parse('${baseUrl}corporate/invoice/generate'),
        headers: _getHeaders(token),
        body: json.encode({
          'month': month,
          'format': format,
        }),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['invoice_url'];
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return null;
  }

  Future<bool> bulkUpload(String token, String csvUrl, String notifyEmail) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await http.post(
        Uri.parse('${baseUrl}corporate/bulk-bookings/upload'),
        headers: _getHeaders(token),
        body: json.encode({
          'csv_url': csvUrl,
          'notify_email': notifyEmail,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> downloadTemplate(String token) async {
    // In a real Flutter app, we would use something like url_launcher or a specific file download logic.
    // For now, we'll just define the API call.
    try {
      final response = await http.get(
        Uri.parse('${baseUrl}corporate/bulk-booking/template'),
        headers: _getHeaders(token),
      );
      // Logic to save/open binary response...
    } catch (e) {
      _error = e.toString();
    }
  }

  Future<List<dynamic>> fetchAvailableDrivers(String token, double lat, double lng, double radius) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await http.get(
        Uri.parse('${baseUrl}supervisor/drivers/available?lat=$lat&lng=$lng&radius=$radius'),
        headers: _getHeaders(token),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['drivers'];
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return [];
  }
}
