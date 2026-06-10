import '../../core/network/api_client.dart';
import '../../domain/entities/booking_item.dart';
import '../../domain/repositories/bookings_repository.dart';
import '../models/booking_mapper.dart';

class BookingsRepositoryImpl implements BookingsRepository {
  const BookingsRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<void> cancelBooking(String bookingId) async {
    await _client.patchJson(
      '/api/v1/bookings/$bookingId/cancel',
      authMode: AuthMode.required,
    );
  }

  @override
  Future<void> createBooking({
    required String serviceId,
    required DateTime eventDate,
    required String eventTime,
    required int guestsCount,
    String? notes,
    String? variantId,
    Map<String, String>? extraParams,
  }) async {
    final normalizedExtraParams = extraParams == null
        ? null
        : Map<String, String>.fromEntries(
            extraParams.entries.where(
              (entry) =>
                  entry.key.trim().isNotEmpty && entry.value.trim().isNotEmpty,
            ),
          );
    await _client.postJson(
      '/api/v1/bookings',
      authMode: AuthMode.required,
      body: {
        'serviceId': serviceId,
        'eventDate': eventDate.toIso8601String().split('T').first,
        'eventTime': eventTime,
        'guestsCount': guestsCount,
        'customerNotes': notes?.trim().isEmpty == true ? null : notes?.trim(),
        if (variantId?.trim().isNotEmpty == true) 'variantId': variantId!.trim(),
        if (normalizedExtraParams != null && normalizedExtraParams.isNotEmpty)
          'extraParams': normalizedExtraParams,
      },
    );
  }

  @override
  Future<List<BookingItem>> getBookings({String? status}) async {
    final data =
        await _client.getJson(
              '/api/v1/bookings',
              query: {'page': '0', 'size': '50', 'status': status},
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return BookingMapper.fromList(data['content']);
  }
}
