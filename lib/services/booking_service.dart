import 'dart:convert';

import 'package:http/http.dart' as http;

const String baseUrl = 'http://127.0.0.1:8000';

class BookingServiceResult {
  const BookingServiceResult({required this.bookingId, required this.message});

  final String bookingId;
  final String message;
}

class BookingService {
  static Future<BookingServiceResult> createBooking({
    required String roomName,
    required String guestName,
    required String phone,
    required String checkInDate,
    required int nights,
    required int totalAmount,
    required String specialRequest,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/bookings'),
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode({
          'room_name': roomName,
          'guest_name': guestName,
          'phone': phone,
          'check_in_date': checkInDate,
          'nights': nights,
          'total_amount': totalAmount,
          'special_request': specialRequest,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return BookingServiceResult(
          bookingId: body['booking_id'] as String,
          message: body['message'] as String? ??
              'Booking created successfully.',
        );
      }

      throw Exception(
        'StayMate server returned an error (${response.statusCode}). Please try again.',
      );
    } on http.ClientException {
      throw Exception('Could not reach StayMate server. Please try again.');
    } on FormatException {
      throw Exception(
        'StayMate server returned an invalid response. Please try again.',
      );
    }
  }
}
