import test, { before, after, beforeEach } from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import {
  initializeTestEnvironment,
  assertSucceeds,
  assertFails,
} from '@firebase/rules-unit-testing';
import {
  doc,
  getDoc,
  setDoc,
  updateDoc,
  deleteDoc,
  runTransaction,
  serverTimestamp,
} from 'firebase/firestore';

const PROJECT_ID = 'playconnect-b6e0e';
const RULES_PATH = path.resolve(process.cwd(), '..', 'firestore.rules');

let testEnv;

before(async () => {
  testEnv = await initializeTestEnvironment({
    projectId: PROJECT_ID,
    firestore: {
      rules: fs.readFileSync(RULES_PATH, 'utf8'),
      host: '127.0.0.1',
      port: 8085,
    },
  });
});

beforeEach(async () => {
  await testEnv.clearFirestore();
});

after(async () => {
  await testEnv?.cleanup();
});

function canonicalLockId(turfId, slot) {
  return `${turfId}__${slot}`;
}

function buildBookingData({
  bookingId,
  slotLockId,
  turfId = 'turf_apex_01',
  turfName = 'Apex Arena 5v5 Turf',
  sport = 'Football',
  slot = '06:00 AM - 07:00 AM',
  price = 1200,
  userId,
  userName = 'Player One',
  status = 'Active',
}) {
  return {
    bookingId,
    slotLockId: slotLockId ?? canonicalLockId(turfId, slot),
    turfId,
    turfName,
    sport,
    slot,
    price,
    userId,
    userName,
    status,
    createdAt: serverTimestamp(),
  };
}

function buildLockData({
  turfId = 'turf_apex_01',
  slot = '06:00 AM - 07:00 AM',
  bookingId,
  userId,
  isActive = true,
}) {
  return {
    turfId,
    slot,
    bookingId,
    userId,
    isActive,
    updatedAt: serverTimestamp(),
  };
}

function buildAvailabilityData({
  turfId = 'turf_apex_01',
  slot = '06:00 AM - 07:00 AM',
  isActive = true,
}) {
  return {
    turfId,
    slot,
    isActive,
  };
}

async function createValidBooking(db, {
  bookingId,
  userId,
  turfId = 'turf_apex_01',
  slot = '06:00 AM - 07:00 AM',
}) {
  const lockId = canonicalLockId(turfId, slot);
  await runTransaction(db, async (tx) => {
    const availSnap = await tx.get(doc(db, 'slot_availability', lockId));
    assert.equal(availSnap.exists(), false);
    const lockSnap = await tx.get(doc(db, 'slot_locks', lockId));
    assert.equal(lockSnap.exists(), false);

    tx.set(
      doc(db, 'bookings', bookingId),
      buildBookingData({ bookingId, turfId, slot, userId }),
    );
    tx.set(
      doc(db, 'slot_locks', lockId),
      buildLockData({ turfId, slot, bookingId, userId }),
    );
    tx.set(
      doc(db, 'slot_availability', lockId),
      buildAvailabilityData({ turfId, slot }),
    );
  });
}

test('1. Valid booking, lock, and availability creation succeeds', async () => {
  const db = testEnv.authenticatedContext('user_1').firestore();
  await assertSucceeds(createValidBooking(db, { bookingId: 'book_1', userId: 'user_1' }));
});

test('2. Two users attempting the same turf and slot cannot both book', async () => {
  const db1 = testEnv.authenticatedContext('user_1').firestore();
  const db2 = testEnv.authenticatedContext('user_2').firestore();
  const lockId = canonicalLockId('turf_apex_01', '06:00 AM - 07:00 AM');

  await assertSucceeds(createValidBooking(db1, { bookingId: 'book_u1', userId: 'user_1' }));

  await assertFails(
    runTransaction(db2, async (tx) => {
      tx.set(
        doc(db2, 'bookings', 'book_u2'),
        buildBookingData({ bookingId: 'book_u2', userId: 'user_2' }),
      );
      tx.set(
        doc(db2, 'slot_locks', lockId),
        buildLockData({ bookingId: 'book_u2', userId: 'user_2' }),
      );
      tx.set(
        doc(db2, 'slot_availability', lockId),
        buildAvailabilityData({}),
      );
    }),
  );
});

test('3. Modified client using an alternate lock ID is rejected', async () => {
  const db = testEnv.authenticatedContext('user_1').firestore();
  const bookingId = 'book_alt';
  const altLockId = 'alternate_lock_id';

  await assertFails(
    runTransaction(db, async (tx) => {
      tx.set(
        doc(db, 'bookings', bookingId),
        buildBookingData({
          bookingId,
          slotLockId: altLockId,
          userId: 'user_1',
        }),
      );
      tx.set(
        doc(db, 'slot_locks', altLockId),
        buildLockData({ bookingId, userId: 'user_1' }),
      );
      tx.set(
        doc(db, 'slot_availability', altLockId),
        buildAvailabilityData({}),
      );
    }),
  );
});

test('4. Lock ID with incorrect turf ID is rejected', async () => {
  const db = testEnv.authenticatedContext('user_1').firestore();
  const bookingId = 'book_bad_turf';
  const wrongLockId = canonicalLockId('turf_stride_02', '06:00 AM - 07:00 AM');

  await assertFails(
    runTransaction(db, async (tx) => {
      tx.set(
        doc(db, 'bookings', bookingId),
        buildBookingData({
          bookingId,
          turfId: 'turf_apex_01',
          slotLockId: wrongLockId,
          userId: 'user_1',
        }),
      );
      tx.set(
        doc(db, 'slot_locks', wrongLockId),
        buildLockData({
          turfId: 'turf_apex_01',
          bookingId,
          userId: 'user_1',
        }),
      );
      tx.set(
        doc(db, 'slot_availability', wrongLockId),
        buildAvailabilityData({ turfId: 'turf_apex_01' }),
      );
    }),
  );
});

test('5. Lock ID with incorrect slot is rejected', async () => {
  const db = testEnv.authenticatedContext('user_1').firestore();
  const bookingId = 'book_bad_slot';
  const wrongLockId = canonicalLockId('turf_apex_01', '07:00 AM - 08:00 AM');

  await assertFails(
    runTransaction(db, async (tx) => {
      tx.set(
        doc(db, 'bookings', bookingId),
        buildBookingData({
          bookingId,
          slot: '06:00 AM - 07:00 AM',
          slotLockId: wrongLockId,
          userId: 'user_1',
        }),
      );
      tx.set(
        doc(db, 'slot_locks', wrongLockId),
        buildLockData({
          slot: '06:00 AM - 07:00 AM',
          bookingId,
          userId: 'user_1',
        }),
      );
      tx.set(
        doc(db, 'slot_availability', wrongLockId),
        buildAvailabilityData({ slot: '06:00 AM - 07:00 AM' }),
      );
    }),
  );
});

test('6. Booking and lock with mismatched user IDs are rejected', async () => {
  const db = testEnv.authenticatedContext('user_1').firestore();
  const bookingId = 'book_mismatch_uid';
  const lockId = canonicalLockId('turf_apex_01', '06:00 AM - 07:00 AM');

  await assertFails(
    runTransaction(db, async (tx) => {
      tx.set(
        doc(db, 'bookings', bookingId),
        buildBookingData({ bookingId, userId: 'user_1' }),
      );
      tx.set(
        doc(db, 'slot_locks', lockId),
        buildLockData({ bookingId, userId: 'user_2' }),
      );
      tx.set(
        doc(db, 'slot_availability', lockId),
        buildAvailabilityData({}),
      );
    }),
  );
});

test('7. Booking and lock with mismatched booking IDs are rejected', async () => {
  const db = testEnv.authenticatedContext('user_1').firestore();
  const lockId = canonicalLockId('turf_apex_01', '06:00 AM - 07:00 AM');

  await assertFails(
    runTransaction(db, async (tx) => {
      tx.set(
        doc(db, 'bookings', 'book_A'),
        buildBookingData({ bookingId: 'book_A', userId: 'user_1' }),
      );
      tx.set(
        doc(db, 'slot_locks', lockId),
        buildLockData({ bookingId: 'book_B', userId: 'user_1' }),
      );
      tx.set(
        doc(db, 'slot_availability', lockId),
        buildAvailabilityData({}),
      );
    }),
  );
});

test('8. Lock without a matching booking is rejected', async () => {
  const db = testEnv.authenticatedContext('user_1').firestore();
  const lockId = canonicalLockId('turf_apex_01', '06:00 AM - 07:00 AM');

  await assertFails(
    setDoc(
      doc(db, 'slot_locks', lockId),
      buildLockData({ bookingId: 'nonexistent_booking', userId: 'user_1' }),
    ),
  );
});

test('9. Booking without its matching lock and availability is rejected', async () => {
  const db = testEnv.authenticatedContext('user_1').firestore();

  await assertFails(
    setDoc(
      doc(db, 'bookings', 'book_no_lock'),
      buildBookingData({ bookingId: 'book_no_lock', userId: 'user_1' }),
    ),
  );
});

test('10. Valid cancellation atomically marks booking Cancelled and removes lock and availability', async () => {
  const db = testEnv.authenticatedContext('user_1').firestore();
  const bookingId = 'book_cancel_ok';
  const lockId = canonicalLockId('turf_apex_01', '06:00 AM - 07:00 AM');

  await assertSucceeds(createValidBooking(db, { bookingId, userId: 'user_1' }));

  await assertSucceeds(
    runTransaction(db, async (tx) => {
      tx.update(doc(db, 'bookings', bookingId), { status: 'Cancelled' });
      tx.delete(doc(db, 'slot_locks', lockId));
      tx.delete(doc(db, 'slot_availability', lockId));
    }),
  );
});

test('11. Cancellation without releasing the lock is rejected', async () => {
  const db = testEnv.authenticatedContext('user_1').firestore();
  const bookingId = 'book_cancel_no_unlock';

  await assertSucceeds(createValidBooking(db, { bookingId, userId: 'user_1' }));

  await assertFails(
    updateDoc(doc(db, 'bookings', bookingId), { status: 'Cancelled' }),
  );
});

test('12. Lock deletion referencing an unrelated cancelled booking is rejected', async () => {
  const db = testEnv.authenticatedContext('user_1').firestore();
  const cancelledId = 'book_1_cancelled';
  const activeId = 'book_2_active';
  const lock1 = canonicalLockId('turf_apex_01', '06:00 AM - 07:00 AM');
  const lock2 = canonicalLockId('turf_apex_01', '07:00 AM - 08:00 AM');

  await assertSucceeds(
    createValidBooking(db, {
      bookingId: cancelledId,
      userId: 'user_1',
      slot: '06:00 AM - 07:00 AM',
    }),
  );

  await assertSucceeds(
    runTransaction(db, async (tx) => {
      tx.update(doc(db, 'bookings', cancelledId), { status: 'Cancelled' });
      tx.delete(doc(db, 'slot_locks', lock1));
      tx.delete(doc(db, 'slot_availability', lock1));
    }),
  );

  await assertSucceeds(
    createValidBooking(db, {
      bookingId: activeId,
      userId: 'user_1',
      slot: '07:00 AM - 08:00 AM',
    }),
  );

  await assertFails(deleteDoc(doc(db, 'slot_locks', lock2)));
});

test('13. Arbitrary booking field modification is rejected', async () => {
  const db = testEnv.authenticatedContext('user_1').firestore();
  const bookingId = 'book_tamper';

  await assertSucceeds(createValidBooking(db, { bookingId, userId: 'user_1' }));

  await assertFails(updateDoc(doc(db, 'bookings', bookingId), { price: 1 }));
  await assertFails(
    updateDoc(doc(db, 'bookings', bookingId), {
      status: 'Cancelled',
      price: 1,
    }),
  );
});

test('14. Arbitrary slot-lock and availability updates are rejected', async () => {
  const db = testEnv.authenticatedContext('user_1').firestore();
  const bookingId = 'book_lock_upd';
  const lockId = canonicalLockId('turf_apex_01', '06:00 AM - 07:00 AM');

  await assertSucceeds(createValidBooking(db, { bookingId, userId: 'user_1' }));

  await assertFails(
    updateDoc(doc(db, 'slot_locks', lockId), { isActive: false }),
  );
  await assertFails(
    updateDoc(doc(db, 'slot_availability', lockId), { isActive: false }),
  );
});

test('15. Existing user profile operations continue to work and enforce validation', async () => {
  const db1 = testEnv.authenticatedContext('user_1').firestore();
  const db2 = testEnv.authenticatedContext('user_2').firestore();

  await assertSucceeds(
    setDoc(doc(db1, 'users', 'user_1'), {
      name: 'User One',
      email: 'u1@example.com',
      phone: '',
      favoriteSport: 'Cricket',
      skillLevel: 'Intermediate',
      bio: '',
      createdAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    }),
  );

  await assertSucceeds(getDoc(doc(db1, 'users', 'user_1')));
  await assertFails(getDoc(doc(db2, 'users', 'user_1')));

  await assertSucceeds(
    setDoc(
      doc(db1, 'users', 'user_1'),
      {
        name: 'User One Updated',
        phone: '+91 99999 99999',
        favoriteSport: 'Football',
        skillLevel: 'Advanced',
        bio: 'Striker',
        updatedAt: serverTimestamp(),
      },
      { merge: true },
    ),
  );

  await assertFails(
    updateDoc(doc(db1, 'users', 'user_1'), { email: 'hacked@example.com' }),
  );
  await assertFails(deleteDoc(doc(db1, 'users', 'user_1')));
});

test('16. Unauthenticated access is rejected', async () => {
  const unauthDb = testEnv.unauthenticatedContext().firestore();
  const lockId = canonicalLockId('turf_apex_01', '06:00 AM - 07:00 AM');

  await assertFails(getDoc(doc(unauthDb, 'users', 'user_1')));
  await assertFails(getDoc(doc(unauthDb, 'bookings', 'book_1')));
  await assertFails(getDoc(doc(unauthDb, 'slot_locks', lockId)));
  await assertFails(getDoc(doc(unauthDb, 'slot_availability', lockId)));
  await assertFails(
    setDoc(
      doc(unauthDb, 'bookings', 'book_unauth'),
      buildBookingData({ bookingId: 'book_unauth', userId: 'user_1' }),
    ),
  );
});

test('17. Owner can read their private lock', async () => {
  const db1 = testEnv.authenticatedContext('user_1').firestore();
  const lockId = canonicalLockId('turf_apex_01', '06:00 AM - 07:00 AM');

  await assertSucceeds(createValidBooking(db1, { bookingId: 'book_own', userId: 'user_1' }));
  const snap = await assertSucceeds(getDoc(doc(db1, 'slot_locks', lockId)));
  assert.equal(snap.data()?.userId, 'user_1');
});

test('18. Another authenticated user cannot read another user private lock', async () => {
  const db1 = testEnv.authenticatedContext('user_1').firestore();
  const db2 = testEnv.authenticatedContext('user_2').firestore();
  const lockId = canonicalLockId('turf_apex_01', '06:00 AM - 07:00 AM');

  await assertSucceeds(createValidBooking(db1, { bookingId: 'book_priv', userId: 'user_1' }));
  await assertFails(getDoc(doc(db2, 'slot_locks', lockId)));
});

test('19. Authenticated users can read public availability without userId or bookingId', async () => {
  const db1 = testEnv.authenticatedContext('user_1').firestore();
  const db2 = testEnv.authenticatedContext('user_2').firestore();
  const lockId = canonicalLockId('turf_apex_01', '06:00 AM - 07:00 AM');

  await assertSucceeds(createValidBooking(db1, { bookingId: 'book_avail', userId: 'user_1' }));
  const snap = await assertSucceeds(getDoc(doc(db2, 'slot_availability', lockId)));
  assert.deepEqual(snap.data(), {
    turfId: 'turf_apex_01',
    slot: '06:00 AM - 07:00 AM',
    isActive: true,
  });
});

test('20. Availability cannot be created without a matching lock and booking', async () => {
  const db1 = testEnv.authenticatedContext('user_1').firestore();
  const lockId = canonicalLockId('turf_apex_01', '06:00 AM - 07:00 AM');

  await assertFails(
    setDoc(doc(db1, 'slot_availability', lockId), buildAvailabilityData({})),
  );
});

test('21. Availability cannot be deleted while its lock remains', async () => {
  const db1 = testEnv.authenticatedContext('user_1').firestore();
  const lockId = canonicalLockId('turf_apex_01', '06:00 AM - 07:00 AM');

  await assertSucceeds(createValidBooking(db1, { bookingId: 'book_avail_del', userId: 'user_1' }));
  await assertFails(deleteDoc(doc(db1, 'slot_availability', lockId)));
});

test('22. Lock cannot be independently deleted while availability remains', async () => {
  const db1 = testEnv.authenticatedContext('user_1').firestore();
  const bookingId = 'book_lock_keep_avail';
  const lockId = canonicalLockId('turf_apex_01', '06:00 AM - 07:00 AM');

  await assertSucceeds(createValidBooking(db1, { bookingId, userId: 'user_1' }));

  await assertFails(
    runTransaction(db1, async (tx) => {
      tx.update(doc(db1, 'bookings', bookingId), { status: 'Cancelled' });
      tx.delete(doc(db1, 'slot_locks', lockId));
      // Intentionally omit deleting slot_availability
    }),
  );
});

test('23. Booking cancellation removing only lock without availability is rejected', async () => {
  const db1 = testEnv.authenticatedContext('user_1').firestore();
  const bookingId = 'book_cancel_partial';
  const lockId = canonicalLockId('turf_apex_01', '06:00 AM - 07:00 AM');

  await assertSucceeds(createValidBooking(db1, { bookingId, userId: 'user_1' }));

  await assertFails(
    runTransaction(db1, async (tx) => {
      tx.update(doc(db1, 'bookings', bookingId), { status: 'Cancelled' });
      tx.delete(doc(db1, 'slot_locks', lockId));
    }),
  );
});

test('24. slot_availability rejects extra sensitive fields like userId or bookingId', async () => {
  const db1 = testEnv.authenticatedContext('user_1').firestore();
  const bookingId = 'book_extra_avail';
  const lockId = canonicalLockId('turf_apex_01', '06:00 AM - 07:00 AM');

  await assertFails(
    runTransaction(db1, async (tx) => {
      tx.set(
        doc(db1, 'bookings', bookingId),
        buildBookingData({ bookingId, userId: 'user_1' }),
      );
      tx.set(
        doc(db1, 'slot_locks', lockId),
        buildLockData({ bookingId, userId: 'user_1' }),
      );
      tx.set(doc(db1, 'slot_availability', lockId), {
        ...buildAvailabilityData({}),
        userId: 'user_1',
        bookingId,
      });
    }),
  );
});

test('25. Invalid clock time format in slot is rejected', async () => {
  const db1 = testEnv.authenticatedContext('user_1').firestore();
  await assertFails(
    createValidBooking(db1, {
      bookingId: 'book_bad_clock',
      userId: 'user_1',
      slot: '99:99 AM - 00:75 PM',
    }),
  );
});

test('26. Second user sees slot_availability as active without permission error and can rebook after cancellation', async () => {
  const db1 = testEnv.authenticatedContext('user_1').firestore();
  const db2 = testEnv.authenticatedContext('user_2').firestore();
  const lockId = canonicalLockId('turf_apex_01', '06:00 AM - 07:00 AM');

  await assertSucceeds(createValidBooking(db1, { bookingId: 'book_first', userId: 'user_1' }));

  const availSnap = await assertSucceeds(getDoc(doc(db2, 'slot_availability', lockId)));
  assert.equal(availSnap.exists(), true);
  assert.equal(availSnap.data()?.isActive, true);

  await assertSucceeds(
    runTransaction(db1, async (tx) => {
      tx.update(doc(db1, 'bookings', 'book_first'), { status: 'Cancelled' });
      tx.delete(doc(db1, 'slot_locks', lockId));
      tx.delete(doc(db1, 'slot_availability', lockId));
    }),
  );

  await assertSucceeds(createValidBooking(db2, { bookingId: 'book_rebook', userId: 'user_2' }));
});

function buildMatchData({
  matchId,
  creatorId,
  creatorName = 'Host Player',
  totalPlayersRequired = 2,
}) {
  return {
    matchId,
    title: 'Evening 5v5',
    sport: 'Football',
    turfId: 'turf_apex_01',
    turfName: 'Apex Arena 5v5 Turf',
    location: 'Koramangala, Bengaluru',
    date: serverTimestamp(),
    time: '06:00 PM',
    skillLevel: 'Intermediate',
    description: 'Friendly game',
    totalPlayersRequired,
    participantIds: [creatorId],
    participantNames: [`${creatorName} (Host)`],
    creatorId,
    creatorName,
    status: 'Open',
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
  };
}

test('27. Matchmaking: host can create, user_2 can join (fills match) and leave (reopens), duplicate/full/unauthorized rejected', async () => {
  const db1 = testEnv.authenticatedContext('user_1').firestore();
  const db2 = testEnv.authenticatedContext('user_2').firestore();
  const db3 = testEnv.authenticatedContext('user_3').firestore();
  const matchId = 'match_test_1';

  await assertSucceeds(
    setDoc(
      doc(db1, 'matches', matchId),
      buildMatchData({ matchId, creatorId: 'user_1', totalPlayersRequired: 2 }),
    ),
  );

  // Duplicate join by host rejected
  await assertFails(
    updateDoc(doc(db1, 'matches', matchId), {
      participantIds: ['user_1', 'user_1'],
      participantNames: ['Host Player (Host)', 'Host Player'],
      status: 'Full',
      updatedAt: serverTimestamp(),
    }),
  );

  // User 2 joins -> status becomes Full
  await assertSucceeds(
    updateDoc(doc(db2, 'matches', matchId), {
      participantIds: ['user_1', 'user_2'],
      participantNames: ['Host Player (Host)', 'User Two'],
      status: 'Full',
      updatedAt: serverTimestamp(),
    }),
  );

  // User 3 cannot join full match
  await assertFails(
    updateDoc(doc(db3, 'matches', matchId), {
      participantIds: ['user_1', 'user_2', 'user_3'],
      participantNames: ['Host Player (Host)', 'User Two', 'User Three'],
      status: 'Full',
      updatedAt: serverTimestamp(),
    }),
  );

  // User 2 leaves -> status reopens to Open
  await assertSucceeds(
    updateDoc(doc(db2, 'matches', matchId), {
      participantIds: ['user_1'],
      participantNames: ['Host Player (Host)'],
      status: 'Open',
      updatedAt: serverTimestamp(),
    }),
  );

  // Non-host cannot cancel match
  await assertFails(
    updateDoc(doc(db2, 'matches', matchId), {
      status: 'Cancelled',
      updatedAt: serverTimestamp(),
    }),
  );

  // Host can cancel match
  await assertSucceeds(
    updateDoc(doc(db1, 'matches', matchId), {
      status: 'Cancelled',
      updatedAt: serverTimestamp(),
    }),
  );

  // User 3 cannot join cancelled match
  await assertFails(
    updateDoc(doc(db3, 'matches', matchId), {
      participantIds: ['user_1', 'user_3'],
      participantNames: ['Host Player (Host)', 'User Three'],
      status: 'Full',
      updatedAt: serverTimestamp(),
    }),
  );
});
