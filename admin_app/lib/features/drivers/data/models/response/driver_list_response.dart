class DriverListResponse {
  final List<DriverData> drivers;
  final DriverPagination pagination;

  DriverListResponse({
    required this.drivers,
    required this.pagination,
  });

  factory DriverListResponse.fromJson(Map<String, dynamic> json) {
    return DriverListResponse(
      drivers: (json['drivers'] as List? ?? [])
          .map((e) => DriverData.fromJson(e))
          .toList(),
      pagination: DriverPagination.fromJson(json['pagination'] ?? {}),
    );
  }
}

class DriverData {
  final String driverId;
  final String name;
  final String phone;
  final String email;
  final String? photo;
  final String vehicleType;
  final String? vehicleModel;
  final String? vehicleNumberPlate;
  final String? vehicleYear;
  final String status;
  final String submittedAt;
  final String? aadharCardNumber;
  final String? panCardNumber;
  final String? licenseNumber;
  final String? aadharCardPhoto;
  final String? drivingLicensePhoto;
  final String? panCardPhoto;
  final String? panCardImage;
  final String? rcBook;
  final String? insurance;
  final String? signatureUrl;
  final Map<String, String> documents;

  DriverData({
    required this.driverId,
    required this.name,
    required this.phone,
    required this.email,
    this.photo,
    required this.vehicleType,
    this.vehicleModel,
    this.vehicleNumberPlate,
    this.vehicleYear,
    required this.status,
    required this.submittedAt,
    this.aadharCardNumber,
    this.panCardNumber,
    this.licenseNumber,
    this.aadharCardPhoto,
    this.drivingLicensePhoto,
    this.panCardPhoto,
    this.panCardImage,
    this.rcBook,
    this.insurance,
    this.signatureUrl,
    required this.documents,
  });

  factory DriverData.fromJson(Map<String, dynamic> json) {
    return DriverData(
      driverId: json['driverId'] ?? json['_id'] ?? '',
      name: json['name'] ?? '',
      phone: json['mobileNumber'] ?? json['phone'] ?? '',
      email: json['email'] ?? '',
      photo: json['photo'],
      vehicleType: json['vehicleType'] ?? json['vehicleModel'] ?? '',
      vehicleModel: json['vehicleModel'],
      vehicleNumberPlate: json['vehicleNumberPlate'],
      vehicleYear: json['vehicleYear'],
      status: json['status'] ?? 'pending',
      submittedAt: json['submittedAt'] ?? json['createdAt'] ?? '',
      aadharCardNumber: json['aadharCardNumber'],
      panCardNumber: json['panCardNumber'],
      licenseNumber: json['drivingLicenseNumber'] ?? json['licenseNumber'],
      aadharCardPhoto: json['aadharCard'] ?? json['aadharCardPhoto'],
      drivingLicensePhoto: json['drivingLicense'] ?? json['drivingLicensePhoto'],
      panCardPhoto: json['panCardImage'] ?? json['panCardPhoto'],
      panCardImage: json['panCardImage'],
      rcBook: json['rcBook'],
      insurance: json['insurance'],
      signatureUrl: json['signature'] ?? json['signatureUrl'],
      documents: Map<String, String>.from(json['documents'] ?? {}),
    );
  }
}

class DriverPagination {
  final int page;
  final int total;

  DriverPagination({
    required this.page,
    required this.total,
  });

  factory DriverPagination.fromJson(Map<String, dynamic> json) {
    return DriverPagination(
      page: json['page'] ?? 1,
      total: json['total'] ?? 0,
    );
  }
}
