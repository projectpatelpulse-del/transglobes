class BookingListRequest {
  final String? type; // ride/rental/outstation
  final String? status; // pending/active/completed/cancelled
  final String? city;
  final int page;

  BookingListRequest({
    this.type,
    this.status,
    this.city,
    this.page = 1,
  });

  Map<String, dynamic> toJson() {
    return {
      if (type != null) 'type': type,
      if (status != null) 'status': status,
      if (city != null) 'city': city,
      'page': page,
    };
  }
}
