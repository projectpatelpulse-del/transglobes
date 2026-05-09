class CorporateListResponse {
  final List<CorporateAccountData> accounts;
  final CorporatePagination pagination;

  CorporateListResponse({
    required this.accounts,
    required this.pagination,
  });

  factory CorporateListResponse.fromJson(Map<String, dynamic> json) {
    return CorporateListResponse(
      accounts: (json['accounts'] as List? ?? [])
          .map((e) => CorporateAccountData.fromJson(e))
          .toList(),
      pagination: CorporatePagination.fromJson(json['pagination'] ?? {}),
    );
  }
}

class CorporateAccountData {
  final String corpId;
  final String companyName;
  final String contactEmail;
  final double creditLimit;
  final double usedCredit;
  final String status;

  CorporateAccountData({
    required this.corpId,
    required this.companyName,
    required this.contactEmail,
    required this.creditLimit,
    required this.usedCredit,
    required this.status,
  });

  factory CorporateAccountData.fromJson(Map<String, dynamic> json) {
    return CorporateAccountData(
      corpId: json['corpId'] ?? '',
      companyName: json['companyName'] ?? '',
      contactEmail: json['contactEmail'] ?? '',
      creditLimit: (json['creditLimit'] ?? 0).toDouble(),
      usedCredit: (json['usedCredit'] ?? 0).toDouble(),
      status: json['status'] ?? '',
    );
  }
}

class CorporatePagination {
  final int page;
  final int total;

  CorporatePagination({
    required this.page,
    required this.total,
  });

  factory CorporatePagination.fromJson(Map<String, dynamic> json) {
    return CorporatePagination(
      page: json['page'] ?? 1,
      total: json['total'] ?? 0,
    );
  }
}
