import 'package:flutter_test/flutter_test.dart';
import 'package:playconnect/models/turf.dart';
import 'package:playconnect/services/booking_service.dart';

void main() {
  group('BookingService Unit Tests', () {
    late BookingService bookingService;
    late Turf sampleTurf;

    setUp(() {
      bookingService = BookingService();
      sampleTurf = const Turf(
        id: 'test_turf_1',
        name: 'Koramangala Sports Arena',
        location: 'Koramangala, Bengaluru',
        sport: 'Football',
        hourlyPrice: 1200.0,
        rating: 4.8,
        description: 'Test turf description',
        availableSlots: [
          '06:00 AM - 07:00 AM',
          '07:00 AM - 08:00 AM',
          '08:00 PM - 09:00 PM',
        ],
      );
    });

    test('Successful booking creation', () {
      final result = bookingService.createBooking(
        turf: sampleTurf,
        slot: '06:00 AM - 07:00 AM',
        userId: 'user_test_1',
        userName: 'Aarav Patel',
      );

      expect(result.success, isTrue);
      expect(result.booking, isNotNull);
      expect(result.booking!.turfId, equals('test_turf_1'));
      expect(result.booking!.slot, equals('06:00 AM - 07:00 AM'));
      expect(result.booking!.userId, equals('user_test_1'));
      expect(result.booking!.status, equals('Active'));
      expect(
        bookingService.isSlotBooked('test_turf_1', '06:00 AM - 07:00 AM'),
        isTrue,
      );
    });

    test('Duplicate booking prevention for the same turf and slot', () {
      // First booking succeeds
      final firstResult = bookingService.createBooking(
        turf: sampleTurf,
        slot: '07:00 AM - 08:00 AM',
        userId: 'user_test_1',
        userName: 'Aarav Patel',
      );
      expect(firstResult.success, isTrue);

      // Attempting to book the exact same slot must fail
      final secondResult = bookingService.createBooking(
        turf: sampleTurf,
        slot: '07:00 AM - 08:00 AM',
        userId: 'user_test_2',
        userName: 'Rohan Gupta',
      );

      expect(secondResult.success, isFalse);
      expect(secondResult.message, contains('already reserved'));
    });

    test('Booking cancellation and immediate slot release', () {
      final bookResult = bookingService.createBooking(
        turf: sampleTurf,
        slot: '08:00 PM - 09:00 PM',
        userId: 'user_test_1',
        userName: 'Aarav Patel',
      );
      expect(bookResult.success, isTrue);
      final bookingId = bookResult.booking!.id;
      expect(
        bookingService.isSlotBooked('test_turf_1', '08:00 PM - 09:00 PM'),
        isTrue,
      );

      // Cancel the booking
      final cancelResult = bookingService.cancelBooking(
        bookingId: bookingId,
        userId: 'user_test_1',
      );
      expect(cancelResult.success, isTrue);
      expect(cancelResult.booking!.status, equals('Cancelled'));

      // Slot must now be released and available
      expect(
        bookingService.isSlotBooked('test_turf_1', '08:00 PM - 09:00 PM'),
        isFalse,
      );

      // Re-booking the same released slot must now succeed
      final rebookResult = bookingService.createBooking(
        turf: sampleTurf,
        slot: '08:00 PM - 09:00 PM',
        userId: 'user_test_2',
        userName: 'Rohan Gupta',
      );
      expect(rebookResult.success, isTrue);
    });

    test('Cannot cancel a booking belonging to another user', () {
      final bookResult = bookingService.createBooking(
        turf: sampleTurf,
        slot: '06:00 AM - 07:00 AM',
        userId: 'user_test_1',
        userName: 'Aarav Patel',
      );
      expect(bookResult.success, isTrue);

      // User 2 tries to cancel User 1's booking
      final cancelResult = bookingService.cancelBooking(
        bookingId: bookResult.booking!.id,
        userId: 'user_test_2',
      );
      expect(cancelResult.success, isFalse);
      expect(cancelResult.message, contains('permission'));
    });

    test('Rejection when booking an unlisted slot', () {
      final result = bookingService.createBooking(
        turf: sampleTurf,
        slot: '11:00 PM - 12:00 AM', // Not in sampleTurf.availableSlots
        userId: 'user_test_1',
        userName: 'Aarav Patel',
      );
      expect(result.success, isFalse);
      expect(result.message, contains('not offered'));
    });
  });
}
