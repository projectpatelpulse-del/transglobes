import 'package:dio/dio.dart';
import '../models/request/booking_list_request.dart';
import '../models/response/booking_list_response.dart';
import '../models/request/booking_intervention_request.dart';
import '../models/response/booking_intervention_response.dart';

class AdminBookingRepository {
  final Dio _dio;

  AdminBookingRepository(this._dio);

  Future<BookingListResponse> getBookings(BookingListRequest request) async {
    final response = await _dio.get(
      'admin/bookings',
      queryParameters: request.toJson(),
    );
    return BookingListResponse.fromJson(response.data);
  }

  Future<BookingInterventionResponse> interveneBooking(BookingInterventionRequest request) async {
    final response = await _dio.put(
      'admin/bookings/${request.bookingId}',
      data: request.toJson(),
    );
    return BookingInterventionResponse.fromJson(response.data);
  }
}
