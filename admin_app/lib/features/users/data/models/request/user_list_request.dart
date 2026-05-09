class UserListRequest {
  final int page;
  final int limit;
  final String? status; // active/suspended/all
  final String? search;

  UserListRequest({
    this.page = 1,
    this.limit = 20,
    this.status,
    this.search,
  });

  Map<String, dynamic> toJson() {
    return {
      'page': page,
      'limit': limit,
      if (status != null) 'status': status,
      if (search != null) 'search': search,
    };
  }
}
