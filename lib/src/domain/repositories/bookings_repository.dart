import '../entities/booking_item.dart';

abstract class BookingsRepository {
  Future<List<BookingItem>> getBookings({String? status});

  Future<void> createBooking({
    required String serviceId,
    required DateTime eventDate,
    required String eventTime,
    required int guestsCount,
    String? notes,
    String? variantId,
    Map<String, String>? extraParams,
  });

  Future<void> cancelBooking(String bookingId);
}
