class BookingListResponse {
  final List<BookingData> bookings;
  final BookingPagination pagination;

  BookingListResponse({
    required this.bookings,
    required this.pagination,
  });

  factory BookingListResponse.fromJson(Map<String, dynamic> json) {
    List<dynamic> bookingsList = [];
    if (json['bookings'] is List) {
      bookingsList = json['bookings'];
    } else if (json['bookings'] is Map) {
      // If it's a Map, it might contain { rides: [], logistics: [], shuttles: [] }
      final map = json['bookings'] as Map<String, dynamic>;
      bookingsList = [
        ...(map['rides'] as List? ?? []),
        ...(map['logistics'] as List? ?? []),
        ...(map['shuttles'] as List? ?? []),
      ];
    }

    return BookingListResponse(
      bookings: bookingsList
          .map((e) => BookingData.fromJson(e as Map<String, dynamic>))
          .toList(),
      pagination: BookingPagination.fromJson(json['pagination'] ?? {}),
    );
  }
}

class BookingData {
  final String bookingId;
  final String userId;
  final String? driverId;
  final String type;
  final String status;
  final String pickup;
  final String drop;
  final double fare;
  final String createdAt;

  BookingData({
    required this.bookingId,
    required this.userId,
    this.driverId,
    required this.type,
    required this.status,
    required this.pickup,
    required this.drop,
    required this.fare,
    required this.createdAt,
  });

  factory BookingData.fromJson(Map<String, dynamic> json) {
    // Handle userId being either a String or a populated Map
    String userIdStr = '';
    if (json['userId'] != null) {
      if (json['userId'] is Map) {
        userIdStr = json['userId']['name'] ?? json['userId']['email'] ?? json['userId']['mobileNumber'] ?? json['userId']['phone'] ?? json['userId']['_id']?.toString() ?? 'Unknown User';
      } else {
        userIdStr = json['userId'].toString();
      }
    }

    // Handle pickup being either a String or a Map (for logistics)
    String pickupStr = '';
    if (json['pickupLocation'] != null) {
      pickupStr = json['pickupLocation'].toString();
    } else if (json['pickup'] != null) {
      if (json['pickup'] is Map) {
        pickupStr = json['pickup']['address'] ?? json['pickup']['name'] ?? '';
      } else {
        pickupStr = json['pickup'].toString();
      }
    }

    // Handle drop being either a String or a Map
    String dropStr = '';
    if (json['dropoffLocation'] != null) {
      dropStr = json['dropoffLocation'].toString();
    } else if (json['drop'] != null) {
      if (json['drop'] is Map) {
        dropStr = json['drop']['address'] ?? json['drop']['name'] ?? '';
      } else if (json['dropoff'] is Map) {
        dropStr = json['dropoff']['address'] ?? json['dropoff']['name'] ?? '';
      } else {
        dropStr = json['drop'].toString();
      }
    } else if (json['dropoff'] != null) {
       if (json['dropoff'] is Map) {
        dropStr = json['dropoff']['address'] ?? json['dropoff']['name'] ?? '';
      } else {
        dropStr = json['dropoff'].toString();
      }
    }

    return BookingData(
      bookingId: json['bookingId'] ?? json['_id'] ?? '',
      userId: userIdStr,
      driverId: json['driverId']?.toString(),
      type: json['type'] ?? (json['typeOfGood'] != null ? 'logistics' : 'ride'),
      status: json['status'] ?? '',
      pickup: pickupStr,
      drop: dropStr,
      fare: (json['fare'] ?? json['totalPrice'] ?? 0).toDouble(),
      createdAt: json['createdAt'] ?? '',
    );
  }
}

class BookingPagination {
  final int page;
  final int total;

  BookingPagination({
    required this.page,
    required this.total,
  });

  factory BookingPagination.fromJson(Map<String, dynamic> json) {
    return BookingPagination(
      page: json['page'] ?? 1,
      total: json['total'] ?? 0,
    );
  }
}
