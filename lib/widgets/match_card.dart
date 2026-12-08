import 'package:flutter/material.dart';
import '../models/match.dart';

/// Reusable card displaying an open sports match seeking players.
class MatchCard extends StatelessWidget {
  final Match match;
  final String currentUserId;
  final VoidCallback onJoin;
  final VoidCallback onLeave;
  final VoidCallback? onCancel;
  final VoidCallback? onTap;

  const MatchCard({
    super.key,
    required this.match,
    required this.currentUserId,
    required this.onJoin,
    required this.onLeave,
    this.onCancel,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isFootball = match.sport.toLowerCase() == 'football';
    final isParticipant = match.isParticipant(currentUserId);
    final isCreator = match.isCreator(currentUserId);
    final isFull = match.isFull;
    final isCancelled = match.isCancelled;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E2228),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            // Accented lime border highlights matches where the current user is a participant.
            color: isCancelled
                ? const Color(0xFF3B1D1D)
                : isParticipant
                ? const Color(0xFFCCFF00).withAlpha(150)
                : const Color(0xFF2E3642),
            width: 1.2,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row: Sport badge & Status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Sport pill
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isFootball
                          ? const Color(0xFF064E3B).withAlpha(150)
                          : const Color(0xFF78350F).withAlpha(150),
                      borderRadius: BorderRadius.circular(8),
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
                          size: 13,
                          color: isFootball
                              ? const Color(0xFF10B981)
                              : const Color(0xFFF59E0B),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          match.sport.toUpperCase(),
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

                  // Role/Capacity badges: Cancelled, Host, Joined, Full, or remaining spots
                  if (isCancelled)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF4444).withAlpha(40),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'CANCELLED',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFFF87171),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  else if (isCreator)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3B82F6).withAlpha(40),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(0xFF3B82F6),
                          width: 1,
                        ),
                      ),
                      child: const Text(
                        'Host',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF60A5FA),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  else if (isParticipant)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFCCFF00).withAlpha(30),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(0xFFCCFF00),
                          width: 1,
                        ),
                      ),
                      child: const Text(
                        'Joined',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFFCCFF00),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  else if (isFull)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF4444).withAlpha(40),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'FULL',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFFF87171),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  else
                    Text(
                      '${match.remainingPlaces} spot${match.remainingPlaces > 1 ? 's' : ''} left',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFFA3E635),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),

              // Title
              Text(
                match.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),

              // Date & Time
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_rounded,
                    size: 14,
                    color: Color(0xFF94A3B8),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '${match.date.day}/${match.date.month}/${match.date.year} • ${match.time}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFFCBD5E1),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),

              // Location / Turf
              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 14,
                    color: Color(0xFF94A3B8),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      match.turfName.isNotEmpty
                          ? match.turfName
                          : match.location,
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
              const SizedBox(height: 6),

              // Host & Skill Level
              Row(
                children: [
                  const Icon(
                    Icons.person_outline,
                    size: 14,
                    color: Color(0xFF94A3B8),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      'Host: ${match.creatorName} • ${match.skillLevel}',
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
              const SizedBox(height: 14),

              // Progress bar and players count
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Players: ${match.playersJoined}/${match.totalPlayersRequired}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    '${(match.progress * 100).toInt()}% filled',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              // Progress indicator shows percentage of roster spots filled; changes to red when full.
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: match.progress,
                  minHeight: 6,
                  backgroundColor: const Color(0xFF282F3A),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isFull ? const Color(0xFFEF4444) : const Color(0xFFCCFF00),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Conditional action button: Cancelled, Cancel (host), Leave (participant), Join, or Full
              SizedBox(
                width: double.infinity,
                height: 40,
                child: isCancelled
                    ? OutlinedButton(
                        onPressed: null,
                        style: OutlinedButton.styleFrom(
                          disabledForegroundColor: const Color(0xFF64748B),
                          side: const BorderSide(color: Color(0xFF2E3642)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text('Match Cancelled'),
                      )
                    : isCreator
                    ? OutlinedButton.icon(
                        onPressed: onCancel,
                        icon: const Icon(Icons.cancel_outlined, size: 16),
                        label: const Text('Cancel Match'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFF87171),
                          side: const BorderSide(
                            color: Color(0xFFEF4444),
                            width: 1,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      )
                    : isParticipant
                    ? OutlinedButton.icon(
                        onPressed: onLeave,
                        icon: const Icon(Icons.exit_to_app_rounded, size: 16),
                        label: const Text('Leave Match'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFF87171),
                          side: const BorderSide(
                            color: Color(0xFFEF4444),
                            width: 1,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      )
                    : ElevatedButton.icon(
                        onPressed: isFull ? null : onJoin,
                        icon: const Icon(
                          Icons.person_add_alt_1_rounded,
                          size: 16,
                        ),
                        label: Text(isFull ? 'Match Full' : 'Join Match'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFCCFF00),
                          foregroundColor: const Color(0xFF0F172A),
                          disabledBackgroundColor: const Color(0xFF282F3A),
                          disabledForegroundColor: const Color(0xFF64748B),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 0,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
