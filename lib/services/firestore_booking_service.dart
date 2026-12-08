import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/booking.dart';
import '../models/turf.dart';
import 'booking_service.dart';

class _BookingTransactionException implements Exception {
  final String message;
  const _BookingTransactionException(this.message);
}

/// Firestore-backed booking service using atomic transactions and `slot_locks`
/// to prevent duplicate reservations across concurrent users.
class FirestoreBookingService {
  static final FirestoreBookingService _instance =
      FirestoreBookingService._internal();

  factory FirestoreBookingService() => _instance;

  FirestoreBookingService._internal({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : _firestoreOverride = firestore,
       _authOverride = auth;

  FirestoreBookingService.withDependencies({
    required FirebaseFirestore firestore,
    required FirebaseAuth auth,
  }) : _firestoreOverride = firestore,
       _authOverride = auth;

  final FirebaseFirestore? _firestoreOverride;
  final FirebaseAuth? _authOverride;

  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;

  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _bookingsCollection =>
      _firestore.collection('bookings');

  CollectionReference<Map<String, dynamic>> get _slotLocksCollection =>
      _firestore.collection('slot_locks');

  CollectionReference<Map<String, dynamic>> get _slotAvailabilityCollection =>
      _firestore.collection('slot_availability');

  /// Generates a deterministic composite Firestore document ID for a
  /// `(turfId, slot)` pair in `{turfId}__{slot}` format.
  static String slotLockId(String turfId, String slot) {
    return '${turfId}__$slot';
  }

  /// Watches all bookings belonging to [userId], sorted newest first.
  /// Skips any malformed documents so a single bad record never breaks the stream.
  Stream<List<Booking>> watchUserBookings(String userId) {
    return _bookingsCollection
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          final bookings = <Booking>[];
          for (final doc in snapshot.docs) {
            try {
              final booking = Booking.fromMap(doc.data(), doc.id);
              if (booking.turfId.isNotEmpty && booking.slot.isNotEmpty) {
                bookings.add(booking);
              }
            } catch (_) {
              // Skip malformed booking document without breaking the stream.
            }
          }
          bookings.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return bookings;
        });
  }

  /// Watches active slot availability across all turfs (`turfId -> Set<slot>`).
  Stream<Map<String, Set<String>>> watchActiveBookedSlots() {
    return _slotAvailabilityCollection
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
          final map = <String, Set<String>>{};
          for (final doc in snapshot.docs) {
            try {
              final data = doc.data();
              final turfId = data['turfId'];
              final slot = data['slot'];
              if (turfId is String &&
                  turfId.isNotEmpty &&
                  slot is String &&
                  slot.isNotEmpty) {
                map.putIfAbsent(turfId, () => <String>{}).add(slot);
              }
            } catch (_) {
              // Skip malformed lock document without breaking the stream.
            }
          }
          return map;
        });
  }

  /// Atomically creates a booking and locks the corresponding `(turfId, slot)`
  /// inside a Firestore transaction.
  Future<BookingResult> createBooking({
    required Turf turf,
    required String slot,
    required String userId,
    required String userName,
  }) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null || currentUser.uid != userId) {
      return BookingResult.failure('Please log in to create a booking.');
    }

    if (!turf.availableSlots.contains(slot)) {
      return BookingResult.failure(
        'The selected time slot is not offered by this turf.',
      );
    }

    final bookingRef = _bookingsCollection.doc();
    final lockId = slotLockId(turf.id, slot);
    final lockRef = _slotLocksCollection.doc(lockId);
    final availabilityRef = _slotAvailabilityCollection.doc(lockId);

    try {
      await _firestore.runTransaction((transaction) async {
        // Check public availability first so second users get a clean slot-reserved message.
        final availabilitySnap = await transaction.get(availabilityRef);
        if (availabilitySnap.exists &&
            availabilitySnap.data()?['isActive'] == true) {
          throw _BookingTransactionException(
            'Slot "$slot" is already reserved. Please choose another time.',
          );
        }

        // Read private lock before writing to guarantee atomic duplicate-slot prevention.
        final lockSnap = await transaction.get(lockRef);
        final lockData = lockSnap.data();
        if (lockSnap.exists && lockData?['isActive'] == true) {
          throw _BookingTransactionException(
            'Slot "$slot" is already reserved. Please choose another time.',
          );
        }

        // Atomically write booking record, private lock, and public availability.
        transaction.set(bookingRef, {
          'bookingId': bookingRef.id,
          'slotLockId': lockRef.id,
          'turfId': turf.id,
          'turfName': turf.name,
          'sport': turf.sport,
          'slot': slot,
          'price': turf.hourlyPrice,
          'userId': userId,
          'userName': userName,
          'status': 'Active',
          'createdAt': FieldValue.serverTimestamp(),
        });

        transaction.set(lockRef, {
          'turfId': turf.id,
          'slot': slot,
          'bookingId': bookingRef.id,
          'userId': userId,
          'isActive': true,
          'updatedAt': FieldValue.serverTimestamp(),
        });

        transaction.set(availabilityRef, {
          'turfId': turf.id,
          'slot': slot,
          'isActive': true,
        });
      });

      final createdBooking = Booking(
        id: bookingRef.id,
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

      return BookingResult.success(
        'Booking confirmed for ${turf.name} ($slot)!',
        createdBooking,
      );
    } on _BookingTransactionException catch (e) {
      return BookingResult.failure(e.message);
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        try {
          final availabilitySnap = await availabilityRef.get();
          if (availabilitySnap.exists &&
              availabilitySnap.data()?['isActive'] == true) {
            return BookingResult.failure(
              'Slot "$slot" is already reserved. Please choose another time.',
            );
          }
        } catch (_) {
          // Fall through to standard permission-denied error message.
        }
      }
      return BookingResult.failure(
        e.message ?? 'Could not complete booking. Please try again.',
      );
    } catch (_) {
      return BookingResult.failure(
        'Could not complete booking. Please try again.',
      );
    }
  }

  /// Atomically cancels an active booking owned by [userId] and releases its slot lock.
  Future<BookingResult> cancelBooking({
    required String bookingId,
    required String userId,
  }) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null || currentUser.uid != userId) {
      return BookingResult.failure('Please log in to cancel a booking.');
    }

    final bookingRef = _bookingsCollection.doc(bookingId);

    try {
      late Booking cancelledBooking;

      await _firestore.runTransaction((transaction) async {
        final bookingSnap = await transaction.get(bookingRef);
        final data = bookingSnap.data();
        if (!bookingSnap.exists || data == null) {
          throw const _BookingTransactionException('Booking not found.');
        }

        if (data['userId'] != userId) {
          throw const _BookingTransactionException(
            'You do not have permission to cancel this booking.',
          );
        }

        if (data['status'] == 'Cancelled') {
          throw const _BookingTransactionException(
            'This booking is already cancelled.',
          );
        }

        final existing = Booking.fromMap(data, bookingSnap.id);
        final storedLockId = data['slotLockId'];
        final lockId = (storedLockId is String && storedLockId.isNotEmpty)
            ? storedLockId
            : slotLockId(existing.turfId, existing.slot);
        final lockRef = _slotLocksCollection.doc(lockId);
        final availabilityRef = _slotAvailabilityCollection.doc(lockId);
        // Read both lock and availability before performing any transaction writes.
        final lockSnap = await transaction.get(lockRef);
        final availabilitySnap = await transaction.get(availabilityRef);

        if (lockSnap.exists && lockSnap.data()?['bookingId'] != bookingId) {
          throw const _BookingTransactionException(
            'Slot lock does not match this booking.',
          );
        }

        // Mark booking cancelled and release both private lock and public availability.
        transaction.update(bookingRef, {'status': 'Cancelled'});

        if (lockSnap.exists && lockSnap.data()?['bookingId'] == bookingId) {
          transaction.delete(lockRef);
        }
        if (availabilitySnap.exists) {
          transaction.delete(availabilityRef);
        }

        cancelledBooking = existing.copyWith(status: 'Cancelled');
      });

      return BookingResult.success(
        'Booking for ${cancelledBooking.turfName} cancelled. Time slot is now released.',
        cancelledBooking,
      );
    } on _BookingTransactionException catch (e) {
      return BookingResult.failure(e.message);
    } on FirebaseException catch (e) {
      return BookingResult.failure(
        e.message ?? 'Could not cancel booking. Please try again.',
      );
    } catch (_) {
      return BookingResult.failure(
        'Could not cancel booking. Please try again.',
      );
    }
  }
}
