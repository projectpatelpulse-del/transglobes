import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../data/models/request/booking_intervention_request.dart';
import '../../data/models/response/booking_intervention_response.dart';
import 'booking_providers.dart';

class BookingInterventionController extends StateNotifier<AsyncValue<BookingInterventionResponse>> {
  final Ref _ref;

  BookingInterventionController(this._ref) : super( AsyncValue.data(BookingInterventionResponse(success: false, message: '', bookingId: '')));

  Future<void> intervene(BookingInterventionRequest request) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => 
      _ref.read(adminBookingRepositoryProvider).interveneBooking(request)
    );
  }
}

final bookingInterventionControllerProvider = 
    StateNotifierProvider<BookingInterventionController, AsyncValue<BookingInterventionResponse>>((ref) {
  return BookingInterventionController(ref);
});
