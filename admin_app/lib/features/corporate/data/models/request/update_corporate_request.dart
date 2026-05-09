class UpdateCorporateRequest {
  final String corpId;
  final String companyName;
  final String contactEmail;
  final String status;

  UpdateCorporateRequest({
    required this.corpId,
    required this.companyName,
    required this.contactEmail,
    required this.status,
  });

  Map<String, dynamic> toJson() {
    return {
      'companyName': companyName,
      'contactEmail': contactEmail,
      'status': status,
    };
  }
}
