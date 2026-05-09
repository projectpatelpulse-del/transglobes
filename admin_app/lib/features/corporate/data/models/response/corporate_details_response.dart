class CorporateDetailsResponse {
  final String corpId;
  final String companyName;
  final String gstNumber;
  final String contactEmail;
  final double creditLimit;
  final double usedCredit;
  final int employees;
  final int totalBookings;
  final String status;

  CorporateDetailsResponse({
    required this.corpId,
    required this.companyName,
    required this.gstNumber,
    required this.contactEmail,
    required this.creditLimit,
    required this.usedCredit,
    required this.employees,
    required this.totalBookings,
    required this.status,
  });

  factory CorporateDetailsResponse.fromJson(Map<String, dynamic> json) {
    return CorporateDetailsResponse(
      corpId: json['corpId'] ?? '',
      companyName: json['companyName'] ?? '',
      gstNumber: json['gstNumber'] ?? '',
      contactEmail: json['contactEmail'] ?? '',
      creditLimit: (json['creditLimit'] ?? 0).toDouble(),
      usedCredit: (json['usedCredit'] ?? 0).toDouble(),
      employees: json['employees'] ?? 0,
      totalBookings: json['totalBookings'] ?? 0,
      status: json['status'] ?? '',
    );
  }
}
