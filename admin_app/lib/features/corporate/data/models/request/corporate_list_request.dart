class CorporateListRequest {
  final String? status; // active/inactive
  final int page;

  CorporateListRequest({
    this.status,
    this.page = 1,
  });

  Map<String, dynamic> toJson() {
    return {
      if (status != null) 'status': status,
      'page': page,
    };
  }
}
