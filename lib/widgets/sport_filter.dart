import 'package:flutter/material.dart';

/// Reusable horizontal filter selector for sports (All, Football, Cricket).
class SportFilter extends StatelessWidget {
  final List<String> sports;
  final String selectedSport;
  final ValueChanged<String> onSelected;

  const SportFilter({
    super.key,
    this.sports = const ['All', 'Football', 'Cricket'],
    required this.selectedSport,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    // SingleChildScrollView with horizontal axis allows smooth chip scrolling on small screens.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: sports.map((sport) {
          final isSelected = sport.toLowerCase() == selectedSport.toLowerCase();
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            // ChoiceChip handles selection state and triggers callback to notify parent screens.
            child: ChoiceChip(
              showCheckmark: false,
              avatar: _buildIcon(sport, isSelected),
              label: Text(
                sport,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? const Color(0xFF0F172A) : Colors.white,
                  fontSize: 13,
                ),
              ),
              selected: isSelected,
              selectedColor: const Color(
                0xFFCCFF00,
              ), // Lime green accent for active chip
              backgroundColor: const Color(0xFF1E2228),
              side: BorderSide(
                color: isSelected
                    ? const Color(0xFFCCFF00)
                    : const Color(0xFF2E3642),
                width: 1,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              onSelected: (_) => onSelected(sport),
            ),
          );
        }).toList(),
      ),
    );
  }

  // Returns matching Material icon for sport types.
  Widget? _buildIcon(String sport, bool isSelected) {
    IconData? iconData;
    if (sport.toLowerCase() == 'football') {
      iconData = Icons.sports_soccer;
    } else if (sport.toLowerCase() == 'cricket') {
      iconData = Icons.sports_cricket;
    } else if (sport.toLowerCase() == 'all') {
      iconData = Icons.grid_view_rounded;
    }

    if (iconData == null) return null;
    return Icon(
      iconData,
      size: 16,
      color: isSelected ? const Color(0xFF0F172A) : const Color(0xFF94A3B8),
    );
  }
}
