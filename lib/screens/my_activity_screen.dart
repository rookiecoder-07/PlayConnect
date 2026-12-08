import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../widgets/empty_state.dart';
import '../widgets/match_actions.dart';
import '../models/booking.dart';
import '../models/match.dart';

/// Screen displaying user's active/past demo turf bookings and joined match lobbies.
/// Features a two-tab interface using DefaultTabController.
class MyActivityScreen extends StatelessWidget {
  final AppState state;

  const MyActivityScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    // DefaultTabController coordinates tab selections between TabBar and TabBarView.
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFF0F1115),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0F1115),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 20,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'My Activity',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          bottom: const TabBar(
            indicatorColor: Color(0xFFCCFF00),
            indicatorWeight: 3,
            labelColor: Color(0xFFCCFF00),
            unselectedLabelColor: Color(0xFF94A3B8),
            labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            tabs: [
              Tab(text: 'My Bookings'),
              Tab(text: 'My Matches'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _BookingsTab(state: state),
            _MatchesTab(state: state),
          ],
        ),
      ),
    );
  }
}

class _BookingsTab extends StatelessWidget {
  final AppState state;

  const _BookingsTab({required this.state});

  @override
  Widget build(BuildContext context) {
    final bookings = state.myBookings;

    if (state.isBookingsLoading && bookings.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFCCFF00)),
      );
    }

    if (state.bookingsError != null && bookings.isEmpty) {
      return EmptyState(
        icon: Icons.cloud_off_rounded,
        title: 'Unable to Load Bookings',
        description: state.bookingsError!,
        buttonText: 'Back to Venues',
        onButtonPressed: () => Navigator.pop(context),
      );
    }

    if (bookings.isEmpty) {
      return EmptyState(
        icon: Icons.confirmation_number_outlined,
        title: 'No Turf Bookings Yet',
        description:
            'You haven\'t reserved any sports turf slots yet. Explore venues and pick a slot!',
        buttonText: 'Find a Turf',
        onButtonPressed: () => Navigator.pop(context),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16.0),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final booking = bookings[index];
        return _buildBookingCard(context, booking);
      },
    );
  }

  // Builds individual reservation card with cancellation action for active bookings.
  Widget _buildBookingCard(BuildContext context, Booking booking) {
    final isActive = booking.isActive;
    final isFootball = booking.sport.toLowerCase() == 'football';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E2228),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActive ? const Color(0xFF2E3642) : const Color(0xFF222730),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row: Sport badge & status chip
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isFootball
                        ? const Color(0xFF064E3B).withAlpha(120)
                        : const Color(0xFF78350F).withAlpha(120),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isFootball ? Icons.sports_soccer : Icons.sports_cricket,
                        size: 13,
                        color: isFootball
                            ? const Color(0xFF10B981)
                            : const Color(0xFFF59E0B),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        booking.sport.toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isFootball
                              ? const Color(0xFF10B981)
                              : const Color(0xFFF59E0B),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isActive
                        ? const Color(0xFF15803D).withAlpha(40)
                        : const Color(0xFFEF4444).withAlpha(40),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isActive
                          ? const Color(0xFF15803D)
                          : const Color(0xFFEF4444),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    booking.status.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isActive
                          ? const Color(0xFF4ADE80)
                          : const Color(0xFFF87171),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Turf Name
            Text(
              booking.turfName,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),

            // Slot & Price details
            Row(
              children: [
                const Icon(
                  Icons.access_time_rounded,
                  size: 14,
                  color: Color(0xFFCCFF00),
                ),
                const SizedBox(width: 6),
                Text(
                  booking.slot,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(
                  Icons.receipt_long_outlined,
                  size: 14,
                  color: Color(0xFF94A3B8),
                ),
                const SizedBox(width: 6),
                Text(
                  '₹${booking.price.toInt()} (No payment required)',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Cancellation button triggers confirmation dialog and releases slot upon confirmation.
            if (isActive)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _confirmCancellation(context, booking),
                  icon: const Icon(Icons.cancel_outlined, size: 16),
                  label: const Text('Cancel Reservation & Release Slot'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFF87171),
                    side: const BorderSide(color: Color(0xFFEF4444)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              )
            else
              Text(
                'Slot released back to facility.',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade500,
                  fontStyle: FontStyle.italic,
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _confirmCancellation(BuildContext context, Booking booking) {
    showDialog(
      context: context,
      builder: (dialogCtx) {
        bool isCancelling = false;
        return StatefulBuilder(
          builder: (modalCtx, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E2228),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Text(
                'Cancel Reservation?',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Text(
                'Are you sure you want to cancel your slot for "${booking.turfName}" (${booking.slot})? The slot will immediately become available for others to book.',
                style: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isCancelling
                      ? null
                      : () => Navigator.pop(dialogCtx),
                  child: const Text(
                    'Keep Slot',
                    style: TextStyle(color: Color(0xFF94A3B8)),
                  ),
                ),
                ElevatedButton(
                  onPressed: isCancelling
                      ? null
                      : () async {
                          setDialogState(() => isCancelling = true);
                          final res = await state.cancelBooking(booking.id);
                          if (dialogCtx.mounted) {
                            Navigator.pop(dialogCtx);
                          }
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(res.message),
                              backgroundColor: res.success
                                  ? const Color(0xFF15803D)
                                  : const Color(0xFFB91C1C),
                            ),
                          );
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEF4444),
                    foregroundColor: Colors.white,
                  ),
                  child: isCancelling
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Yes, Cancel'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _MatchesTab extends StatelessWidget {
  final AppState state;

  const _MatchesTab({required this.state});

  @override
  Widget build(BuildContext context) {
    final matches = state.myMatches;

    if (matches.isEmpty) {
      return EmptyState(
        icon: Icons.groups_outlined,
        title: 'No Matches Joined',
        description:
            'You haven\'t joined or hosted any sports matches yet. Join an open game or host your own!',
        buttonText: 'Browse Matches',
        onButtonPressed: () => Navigator.pop(context),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16.0),
      itemCount: matches.length,
      itemBuilder: (context, index) {
        final match = matches[index];
        return _buildMatchItem(context, match);
      },
    );
  }

  Widget _buildMatchItem(BuildContext context, Match match) {
    final isHost = match.isCreator(state.profile.id);
    final isFootball = match.sport.toLowerCase() == 'football';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E2228),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2E3642), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isFootball
                        ? const Color(0xFF064E3B).withAlpha(120)
                        : const Color(0xFF78350F).withAlpha(120),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    match.sport.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isFootball
                          ? const Color(0xFF10B981)
                          : const Color(0xFFF59E0B),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isHost
                        ? const Color(0xFF3B82F6).withAlpha(40)
                        : const Color(0xFFCCFF00).withAlpha(30),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isHost
                          ? const Color(0xFF3B82F6)
                          : const Color(0xFFCCFF00),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    isHost ? 'HOST' : 'PLAYING',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isHost
                          ? const Color(0xFF60A5FA)
                          : const Color(0xFFCCFF00),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              match.title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today,
                  size: 14,
                  color: Color(0xFF94A3B8),
                ),
                const SizedBox(width: 6),
                Text(
                  '${match.date.day}/${match.date.month}/${match.date.year} • ${match.time}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFFCBD5E1),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 14,
                  color: Color(0xFF94A3B8),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    match.location,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF94A3B8),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Roster: ${match.playersJoined} of ${match.totalPlayersRequired} players joined',
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFFA3E635),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: match.isCancelled
                  ? OutlinedButton(
                      onPressed: null,
                      child: const Text('Match Cancelled'),
                    )
                  : isHost
                  ? OutlinedButton.icon(
                      onPressed: () =>
                          MatchActions.confirmCancel(context, state, match),
                      icon: const Icon(Icons.cancel_outlined, size: 16),
                      label: const Text('Cancel Match'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFF87171),
                        side: const BorderSide(color: Color(0xFFEF4444)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    )
                  : OutlinedButton.icon(
                      onPressed: () =>
                          MatchActions.confirmLeave(context, state, match),
                      icon: const Icon(Icons.exit_to_app_rounded, size: 16),
                      label: const Text('Leave Match'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFF87171),
                        side: const BorderSide(color: Color(0xFFEF4444)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
