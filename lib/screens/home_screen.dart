import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../widgets/turf_card.dart';
import '../widgets/match_card.dart';
import '../widgets/match_actions.dart';
import 'turf_details_screen.dart';
import 'create_match_screen.dart';
import 'my_activity_screen.dart';

/// Home dashboard showing branding banner, quick category navigation,
/// featured venues, open match lobbies, and activity shortcuts.
class HomeScreen extends StatelessWidget {
  final AppState state;
  final ValueChanged<int> onNavigateTab;

  const HomeScreen({
    super.key,
    required this.state,
    required this.onNavigateTab,
  });

  @override
  Widget build(BuildContext context) {
    // Limits initial listings to two cards on home to maintain a clean overview.
    final featuredTurfs = state.turfs.take(2).toList();
    final openMatches = state.matches.where((m) => m.isOpen).take(2).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0F1115),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row: branding logo, app name, and My Activity shortcut with active badge.
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFCCFF00),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.sports_soccer_rounded,
                          color: Color(0xFF0F172A),
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'PlayConnect',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  // Ticket icon button navigates to MyActivityScreen; shows dynamic counter badge.
                  IconButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MyActivityScreen(state: state),
                        ),
                      );
                    },
                    icon: Stack(
                      children: [
                        const Icon(
                          Icons.confirmation_number_outlined,
                          color: Colors.white,
                        ),
                        if (state.myActiveBookingsCount > 0)
                          Positioned(
                            right: 0,
                            top: 0,
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: const BoxDecoration(
                                color: Color(0xFFCCFF00),
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '${state.myActiveBookingsCount}',
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    tooltip: 'My Activity',
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Hero Banner with tagline and primary call-to-action buttons.
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1E2836), Color(0xFF131820)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(
                    color: const Color(0xFF2E3642),
                    width: 1.2,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Find your game.\nFind your team.',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Discover certified turf pitches near you and team up with local players for weekend matches.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF94A3B8),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        // Switches bottom navigation directly to Turfs tab (index 1).
                        ElevatedButton.icon(
                          onPressed: () => onNavigateTab(1),
                          icon: const Icon(Icons.search, size: 16),
                          label: const Text('Browse Turfs'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFCCFF00),
                            foregroundColor: const Color(0xFF0F172A),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            elevation: 0,
                          ),
                        ),
                        const SizedBox(width: 10),
                        // Opens match hosting form as a new route.
                        OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CreateMatchScreen(state: state),
                              ),
                            );
                          },
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text('Host Match'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Color(0xFF334155)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // Category row: Tapping Football or Cricket applies the filter and opens the catalog.
              const Text(
                'Explore by Sport',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildCategoryCard(
                      title: 'Football',
                      subtitle: '5v5 & 7v7 Turfs',
                      icon: Icons.sports_soccer,
                      color: const Color(0xFF10B981),
                      onTap: () {
                        state.setTurfSportFilter('Football');
                        onNavigateTab(1);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildCategoryCard(
                      title: 'Cricket',
                      subtitle: 'Box & Pitch Mat',
                      icon: Icons.sports_cricket,
                      color: const Color(0xFFF59E0B),
                      onTap: () {
                        state.setTurfSportFilter('Cricket');
                        onNavigateTab(1);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),

              // Featured Turfs section with live booked slots count.
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Featured Venues',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  TextButton(
                    onPressed: () => onNavigateTab(1),
                    child: const Text(
                      'View All',
                      style: TextStyle(
                        color: Color(0xFFCCFF00),
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ...featuredTurfs.map((turf) {
                return TurfCard(
                  turf: turf,
                  bookedSlotsCount: state.getBookedSlotsForTurf(turf.id).length,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            TurfDetailsScreen(turf: turf, state: state),
                      ),
                    );
                  },
                );
              }),
              const SizedBox(height: 18),

              // Open Matches Section with instant 1-tap join/leave actions.
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Players Needed',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        onNavigateTab(2), // Switches to Matches tab
                    child: const Text(
                      'View All',
                      style: TextStyle(
                        color: Color(0xFFCCFF00),
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ...openMatches.map((match) {
                return MatchCard(
                  match: match,
                  currentUserId: state.profile.id,
                  onTap: () =>
                      MatchActions.showMatchDetails(context, state, match),
                  onJoin: () => MatchActions.handleJoin(context, state, match),
                  onLeave: () =>
                      MatchActions.confirmLeave(context, state, match),
                  onCancel: () =>
                      MatchActions.confirmCancel(context, state, match),
                );
              }),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // Helper method creating reusable category cards.
  Widget _buildCategoryCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E2228),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2E3642), width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withAlpha(35),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
