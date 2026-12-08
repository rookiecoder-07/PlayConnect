import 'package:flutter/material.dart';
import '../models/turf.dart';

/// Reusable card displaying turf facility details.
class TurfCard extends StatelessWidget {
  final Turf turf;
  final VoidCallback onTap;
  final int? bookedSlotsCount;

  const TurfCard({
    super.key,
    required this.turf,
    required this.onTap,
    this.bookedSlotsCount,
  });

  @override
  Widget build(BuildContext context) {
    final isFootball = turf.sport.toLowerCase() == 'football';
    final totalSlots = turf.availableSlots.length;
    // Computes open slots count by subtracting session booked slots from total configured slots.
    final availableCount = bookedSlotsCount != null
        ? (totalSlots - bookedSlotsCount!).clamp(0, totalSlots)
        : totalSlots;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E2228),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2E3642), width: 1),
      ),
      // Material with transparent color provides native touch ink splashes across custom containers.
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Offline-safe vector gradient header banner representing sport category.
              Container(
                height: 100,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(15),
                  ),
                  gradient: LinearGradient(
                    colors: isFootball
                        ? [const Color(0xFF064E3B), const Color(0xFF0F172A)]
                        : [const Color(0xFF78350F), const Color(0xFF0F172A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Sport badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A).withAlpha(180),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isFootball
                              ? const Color(0xFF10B981)
                              : const Color(0xFFF59E0B),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isFootball
                                ? Icons.sports_soccer
                                : Icons.sports_cricket,
                            size: 14,
                            color: isFootball
                                ? const Color(0xFF10B981)
                                : const Color(0xFFF59E0B),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            turf.sport.toUpperCase(),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                              color: isFootball
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFFF59E0B),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Rating chip
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A).withAlpha(200),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: Color(0xFFFACC15),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            turf.rating.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Turf details content
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      turf.name,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 15,
                          color: Color(0xFF94A3B8),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            turf.location,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF94A3B8),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow
                                .ellipsis, // Prevents text overflow on smaller devices
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Price & Slot count row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // RichText allows inline combination of distinct font sizes, colors, and weights.
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: '₹${turf.hourlyPrice.toInt()}',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFCCFF00), // Lime green accent
                                ),
                              ),
                              const TextSpan(
                                text: ' / hour',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF94A3B8),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Real-time slot availability tag with conditional green/red status coloring.
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF282F3A),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '$availableCount/$totalSlots slots open',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: availableCount > 0
                                  ? const Color(0xFFA3E635)
                                  : const Color(0xFFEF4444),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
