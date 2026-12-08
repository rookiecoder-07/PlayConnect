import '../models/booking.dart';
import '../models/turf.dart';

/// Result object for booking operations providing clear status and message.
class BookingResult {
  final bool success;
  final String message;
  final Booking? booking;

  const BookingResult({
    required this.success,
    required this.message,
    this.booking,
  });

  factory BookingResult.success(String message, [Booking? booking]) {
    return BookingResult(success: true, message: message, booking: booking);
  }

  factory BookingResult.failure(String message) {
    return BookingResult(success: false, message: message);
  }
}

/// Business logic service for demo turf reservations.
/// Decoupled from UI widgets to enable fast unit testing and future Firebase integration.
class BookingService {
  final List<Booking> _bookings = [];

  BookingService([List<Booking>? initialBookings]) {
    if (initialBookings != null) {
      _bookings.addAll(initialBookings);
    }
  }

  /// Returns an unmodifiable list of all bookings.
  List<Booking> getAllBookings() => List.unmodifiable(_bookings);

  /// Returns active bookings for a specific user.
  List<Booking> getBookingsForUser(String userId) {
    return _bookings.where((b) => b.userId == userId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  /// Core collision check: verifies if a slot has an active reservation for the specified turf.
  bool isSlotBooked(String turfId, String slot) {
    return _bookings.any(
      (b) => b.turfId == turfId && b.slot == slot && b.isActive,
    );
  }

  /// Returns all currently booked slots for a specific turf.
  Set<String> getBookedSlotsForTurf(String turfId) {
    return _bookings
        .where((b) => b.turfId == turfId && b.isActive)
        .map((b) => b.slot)
        .toSet();
  }

  /// Attempts to create a demonstration booking.
  /// Validates slot presence, checks collision, and stores a new immutable record.
  BookingResult createBooking({
    required Turf turf,
    required String slot,
    required String userId,
    required String userName,
  }) {
    // Rejects slots not listed under the turf's operational schedule.
    if (!turf.availableSlots.contains(slot)) {
      return BookingResult.failure(
        'The selected time slot is not offered by this turf.',
      );
    }

    // Prevents double booking on the same turf and time slot.
    if (isSlotBooked(turf.id, slot)) {
      return BookingResult.failure(
        'Slot "$slot" is already reserved. Please choose another time.',
      );
    }

    // Generates a unique timestamp-derived booking identifier.
    final newBooking = Booking(
      id: 'book_${DateTime.now().millisecondsSinceEpoch}_${turf.id.split('_').last}',
      turfId: turf.id,
      turfName: turf.name,
      sport: turf.sport,
      slot: slot,
      price: turf.hourlyPrice,
      userId: userId,
      userName: userName,
      status: 'Active',
      createdAt: DateTime.now(),
    );

    _bookings.add(newBooking);
    return BookingResult.success(
      'Booking confirmed for ${turf.name} ($slot)!',
      newBooking,
    );
  }

  /// Cancels an active booking and immediately releases the reserved slot.
  BookingResult cancelBooking({
    required String bookingId,
    required String userId,
  }) {
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index == -1) {
      return BookingResult.failure('Booking not found.');
    }

    final existing = _bookings[index];
    // Authorization check ensuring users cannot cancel others' reservations.
    if (existing.userId != userId) {
      return BookingResult.failure(
        'You do not have permission to cancel this booking.',
      );
    }

    if (existing.isCancelled) {
      return BookingResult.failure('This booking is already cancelled.');
    }

    // Marks status as Cancelled; since isSlotBooked filters by isActive, the slot becomes free.
    final updated = existing.copyWith(status: 'Cancelled');
    _bookings[index] = updated;

    return BookingResult.success(
      'Booking for ${existing.turfName} cancelled. Time slot is now released.',
      updated,
    );
  }

  /// Clears all bookings (used for demo data reset).
  void clear() {
    _bookings.clear();
  }
}
