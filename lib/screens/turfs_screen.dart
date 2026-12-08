import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../widgets/sport_filter.dart';
import '../widgets/turf_card.dart';
import '../widgets/empty_state.dart';
import 'turf_details_screen.dart';

/// Screen displaying the complete sports turf catalog with sport-filtering capabilities.
class TurfsScreen extends StatelessWidget {
  final AppState state;

  const TurfsScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    // Queries filtered venues dynamically from AppState based on selected category chip.
    final turfs = state.filteredTurfs;

    return Scaffold(
      backgroundColor: const Color(0xFF0F1115),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F1115),
        elevation: 0,
        title: const Text(
          'Turf Discovery',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Filter Chips (All, Football, Cricket) that update shared state on selection.
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: SportFilter(
              selectedSport: state.selectedTurfSportFilter,
              onSelected: (sport) => state.setTurfSportFilter(sport),
            ),
          ),
          const SizedBox(height: 8),

          // Showing count info
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              'Showing ${turfs.length} venues in Bengaluru',
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF94A3B8),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // ListView builder renders visible cards on demand for high scrolling efficiency.
          Expanded(
            child: turfs.isEmpty
                ? EmptyState(
                    icon: Icons.stadium_outlined,
                    title: 'No Turfs Found',
                    description:
                        'No venues currently match "${state.selectedTurfSportFilter}". Try switching filters.',
                    buttonText: 'Show All Turfs',
                    onButtonPressed: () => state.setTurfSportFilter('All'),
                  )
                : ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 4.0,
                    ),
                    itemCount: turfs.length,
                    itemBuilder: (context, index) {
                      final turf = turfs[index];
                      return TurfCard(
                        turf: turf,
                        bookedSlotsCount: state
                            .getBookedSlotsForTurf(turf.id)
                            .length,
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
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
