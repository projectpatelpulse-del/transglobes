import '../../../core/repositories/base_repository.dart';
import '../../../core/network/api_response.dart';
import '../../../core/network/error_handler.dart';
// Add imports for models
import '../models/response/driver_profile_response.dart';
import '../models/request/update_driver_status_request.dart';
import '../models/response/update_driver_status_response.dart';
import '../models/response/driver_wallet_response.dart';
import '../models/response/earnings_pagination_model.dart';
import '../models/request/payout_request_model.dart';
import '../models/response/payout_response_model.dart';
import '../models/response/booking_history_model.dart';
import '../models/response/current_booking_response.dart';
import '../models/request/accept_booking_request.dart';
import '../models/response/accept_booking_response.dart';
import '../models/request/reject_booking_request.dart';
import '../models/response/reject_booking_response.dart';
import '../models/request/update_location_request.dart';
import '../models/response/update_location_response.dart';
import '../models/request/start_trip_request.dart';
import '../models/response/start_trip_response.dart';
import '../models/request/complete_trip_request.dart';
import '../models/response/complete_trip_response.dart';
import '../models/response/notification_response_model.dart';
import '../models/request/logout_request_model.dart';
import '../models/response/logout_response_model.dart';

class DriverRepository extends BaseRepository {
  DriverRepository(super.apiClient);

  Future<ApiResponse<DriverProfileResponseModel>> getDriverProfile() async {
    try {
      final response = await apiClient.get('/driver/profile');
      return ApiResponse.fromJson(
        response.data,
        (json) => DriverProfileResponseModel.fromJson(json),
      );
    } catch (e) {
      throw Exception(ErrorHandler.handle(e));
    }
  }

  Future<ApiResponse<UpdateDriverStatusResponse>> updateDriverStatus(
      UpdateDriverStatusRequest request) async {
    try {
      final response =
          await apiClient.put('/driver/status', data: request.toJson());
      return ApiResponse.fromJson(
        response.data,
        (json) => UpdateDriverStatusResponse.fromJson(json),
      );
    } catch (e) {
      throw Exception(ErrorHandler.handle(e));
    }
  }

  Future<ApiResponse<DriverWalletResponseModel>> getDriverWallet() async {
    try {
      final response = await apiClient.get('/driver/wallet');
      return ApiResponse.fromJson(
        response.data,
        (json) => DriverWalletResponseModel.fromJson(json),
      );
    } catch (e) {
      throw Exception(ErrorHandler.handle(e));
    }
  }

  Future<ApiResponse<EarningsPaginationModel>> getDriverEarnings(
      {int page = 1, int limit = 20}) async {
    try {
      final response = await apiClient.get('/driver/earnings',
          queryParameters: {'page': page, 'limit': limit});
      return ApiResponse.fromJson(
        response.data,
        (json) => EarningsPaginationModel.fromJson(json),
      );
    } catch (e) {
      throw Exception(ErrorHandler.handle(e));
    }
  }

  Future<ApiResponse<PayoutResponseModel>> submitPayoutRequest(
      PayoutRequestModel request) async {
    try {
      final response =
          await apiClient.post('/driver/payout', data: request.toJson());
      return ApiResponse.fromJson(
        response.data,
        (json) => PayoutResponseModel.fromJson(json),
      );
    } catch (e) {
      throw Exception(ErrorHandler.handle(e));
    }
  }

  Future<ApiResponse<BookingHistoryModel>> getBookingHistory(
      {int page = 1, int limit = 20, String status = 'completed'}) async {
    try {
      final response = await apiClient.get('/driver/bookings',
          queryParameters: {'page': page, 'limit': limit, 'status': status});
      return ApiResponse.fromJson(
        response.data,
        (json) => BookingHistoryModel.fromJson(json),
      );
    } catch (e) {
      throw Exception(ErrorHandler.handle(e));
    }
  }

  Future<ApiResponse<CurrentBookingResponseModel>> getCurrentBooking() async {
    try {
      final response = await apiClient.get('/driver/current-booking');
      return ApiResponse.fromJson(
        response.data,
        (json) => CurrentBookingResponseModel.fromJson(json),
      );
    } catch (e) {
      throw Exception(ErrorHandler.handle(e));
    }
  }

  Future<ApiResponse<AcceptBookingResponse>> acceptBooking(
      AcceptBookingRequest request) async {
    try {
      final response = await apiClient.post('/driver/accept-booking',
          data: request.toJson());
      return ApiResponse.fromJson(
        response.data,
        (json) => AcceptBookingResponse.fromJson(json),
      );
    } catch (e) {
      throw Exception(ErrorHandler.handle(e));
    }
  }

  Future<ApiResponse<RejectBookingResponse>> rejectBooking(
      RejectBookingRequest request) async {
    try {
      final response = await apiClient.post('/driver/reject-booking',
          data: request.toJson());
      return ApiResponse.fromJson(
        response.data,
        (json) => RejectBookingResponse.fromJson(json),
      );
    } catch (e) {
      throw Exception(ErrorHandler.handle(e));
    }
  }

  Future<ApiResponse<UpdateLocationResponse>> updateLiveLocation(
      UpdateLocationRequest request) async {
    try {
      final response =
          await apiClient.post('/driver/location', data: request.toJson());
      return ApiResponse.fromJson(
        response.data,
        (json) => UpdateLocationResponse.fromJson(json),
      );
    } catch (e) {
      throw Exception(ErrorHandler.handle(e));
    }
  }

  Future<ApiResponse<StartTripResponse>> startTrip(
      StartTripRequest request) async {
    try {
      final response =
          await apiClient.post('/driver/start-trip', data: request.toJson());
      return ApiResponse.fromJson(
        response.data,
        (json) => StartTripResponse.fromJson(json),
      );
    } catch (e) {
      throw Exception(ErrorHandler.handle(e));
    }
  }

  Future<ApiResponse<CompleteTripResponse>> completeTrip(
      CompleteTripRequest request) async {
    try {
      final response =
          await apiClient.post('/driver/complete-trip', data: request.toJson());
      return ApiResponse.fromJson(
        response.data,
        (json) => CompleteTripResponse.fromJson(json),
      );
    } catch (e) {
      throw Exception(ErrorHandler.handle(e));
    }
  }

  Future<ApiResponse<NotificationResponseModel>> getNotifications() async {
    try {
      final response = await apiClient.get('/driver/notifications');
      return ApiResponse.fromJson(
        response.data,
        (json) => NotificationResponseModel.fromJson(json),
      );
    } catch (e) {
      throw Exception(ErrorHandler.handle(e));
    }
  }

  Future<ApiResponse<LogoutResponseModel>> logout(
      LogoutRequestModel request) async {
    try {
      final response =
          await apiClient.post('/auth/logout', data: request.toJson());
      return ApiResponse.fromJson(
        response.data,
        (json) => LogoutResponseModel.fromJson(json),
      );
    } catch (e) {
      throw Exception(ErrorHandler.handle(e));
    }
  }
}
