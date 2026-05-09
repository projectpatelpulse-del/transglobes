class DriverListRequest {
  final String? status; // pending/active/suspended
  final int page;

  DriverListRequest({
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
