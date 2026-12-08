import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../widgets/sport_filter.dart';
import '../widgets/match_card.dart';
import '../widgets/match_actions.dart';
import '../widgets/empty_state.dart';
import 'create_match_screen.dart';

/// Screen displaying all match lobbies seeking players, with sport filter and creation FAB.
class MatchesScreen extends StatelessWidget {
  final AppState state;

  const MatchesScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final matches = state.filteredMatches;

    return Scaffold(
      backgroundColor: const Color(0xFF0F1115),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F1115),
        elevation: 0,
        title: const Text(
          'Player Matchmaking',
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
          // Filter Chips (All, Football, Cricket) filtering match listings by sport.
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: SportFilter(
              selectedSport: state.selectedMatchSportFilter,
              onSelected: (sport) => state.setMatchSportFilter(sport),
            ),
          ),
          const SizedBox(height: 8),

          // Showing count info
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              'Showing ${matches.length} active match lobbies',
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF94A3B8),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Matches List, Loading, Error, or Empty State
          Expanded(
            child: state.isMatchesLoading && matches.isEmpty
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFFCCFF00)),
                  )
                : state.matchesError != null && matches.isEmpty
                ? EmptyState(
                    icon: Icons.cloud_off_rounded,
                    title: 'Unable to Load Matches',
                    description: state.matchesError!,
                    buttonText: 'Host a Match',
                    onButtonPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CreateMatchScreen(state: state),
                        ),
                      );
                    },
                  )
                : matches.isEmpty
                ? EmptyState(
                    icon: Icons.group_off_rounded,
                    title: 'No Matches Found',
                    description:
                        'No matches currently open for "${state.selectedMatchSportFilter}". Be the first to host one!',
                    buttonText: 'Host a Match',
                    onButtonPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CreateMatchScreen(state: state),
                        ),
                      );
                    },
                  )
                : ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 4.0,
                    ),
                    itemCount: matches.length,
                    itemBuilder: (context, index) {
                      final match = matches[index];
                      return MatchCard(
                        match: match,
                        currentUserId: state.profile.id,
                        onTap: () => MatchActions.showMatchDetails(
                          context,
                          state,
                          match,
                        ),
                        onJoin: () =>
                            MatchActions.handleJoin(context, state, match),
                        onLeave: () =>
                            MatchActions.confirmLeave(context, state, match),
                        onCancel: () =>
                            MatchActions.confirmCancel(context, state, match),
                      );
                    },
                  ),
          ),
        ],
      ),
      // FloatingActionButton provides immediate access to host a match from any tab position.
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => CreateMatchScreen(state: state)),
          );
        },
        backgroundColor: const Color(0xFFCCFF00),
        foregroundColor: const Color(0xFF0F172A),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Host Match',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
