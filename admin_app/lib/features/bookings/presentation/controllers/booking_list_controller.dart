import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../data/models/request/booking_list_request.dart';
import '../../data/models/response/booking_list_response.dart';
import 'booking_providers.dart';

class BookingListController extends StateNotifier<AsyncValue<BookingListResponse>> {
  final Ref _ref;

  BookingListController(this._ref) : super(const AsyncValue.loading()) {
    getBookings(BookingListRequest(type: 'ride'));
  }

  Future<void> getBookings(BookingListRequest request) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => 
      _ref.read(adminBookingRepositoryProvider).getBookings(request)
    );
  }
}

final bookingListControllerProvider = 
    StateNotifierProvider<BookingListController, AsyncValue<BookingListResponse>>((ref) {
  return BookingListController(ref);
});
