import 'package:flutter/material.dart';
import '../models/match.dart';
import '../state/app_state.dart';

/// Shared UI helpers for match details sheet and Join / Leave / Cancel actions.
class MatchActions {
  static Future<void> handleJoin(
    BuildContext context,
    AppState state,
    Match match,
  ) async {
    final res = await state.joinMatch(match.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(res.message),
        backgroundColor: res.success
            ? const Color(0xFF15803D)
            : const Color(0xFFB91C1C),
      ),
    );
  }

  static void confirmLeave(BuildContext context, AppState state, Match match) {
    showDialog(
      context: context,
      builder: (dialogCtx) {
        bool isLoading = false;
        return StatefulBuilder(
          builder: (modalCtx, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E2228),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Text(
                'Leave Match?',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Text(
                'Are you sure you want to leave "${match.title}"? Your spot will reopen for other players.',
                style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
              ),
              actions: [
                TextButton(
                  onPressed: isLoading ? null : () => Navigator.pop(dialogCtx),
                  child: const Text('Stay'),
                ),
                ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                          setDialogState(() => isLoading = true);
                          final res = await state.leaveMatch(match.id);
                          if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(res.message),
                              backgroundColor: res.success
                                  ? const Color(0xFF334155)
                                  : const Color(0xFFB91C1C),
                            ),
                          );
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEF4444),
                    foregroundColor: Colors.white,
                  ),
                  child: isLoading
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Leave'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  static void confirmCancel(BuildContext context, AppState state, Match match) {
    showDialog(
      context: context,
      builder: (dialogCtx) {
        bool isLoading = false;
        return StatefulBuilder(
          builder: (modalCtx, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E2228),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Text(
                'Cancel Match?',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Text(
                'Are you sure you want to cancel "${match.title}"? Players will no longer be able to join.',
                style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
              ),
              actions: [
                TextButton(
                  onPressed: isLoading ? null : () => Navigator.pop(dialogCtx),
                  child: const Text('Keep Match'),
                ),
                ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                          setDialogState(() => isLoading = true);
                          final res = await state.cancelMatch(match.id);
                          if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(res.message),
                              backgroundColor: res.success
                                  ? const Color(0xFF334155)
                                  : const Color(0xFFB91C1C),
                            ),
                          );
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEF4444),
                    foregroundColor: Colors.white,
                  ),
                  child: isLoading
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Cancel Match'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  static void showMatchDetails(
    BuildContext context,
    AppState state,
    Match match,
  ) {
    final currentUserId = state.profile.id;
    final isCreator = match.isCreator(currentUserId);
    final isParticipant = match.isParticipant(currentUserId);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E2228),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        final maxHeight = MediaQuery.of(sheetCtx).size.height * 0.85;
        return SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          match.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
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
                          match.status.toUpperCase(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: match.isCancelled
                                ? const Color(0xFFF87171)
                                : const Color(0xFFCCFF00),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _detailRow('Sport', match.sport),
                          _detailRow(
                            'Turf / Venue',
                            match.turfName.isNotEmpty
                                ? match.turfName
                                : match.location,
                          ),
                          _detailRow(
                            'Date & Time',
                            '${match.date.day}/${match.date.month}/${match.date.year} • ${match.time}',
                          ),
                          _detailRow('Host', match.creatorName),
                          _detailRow('Skill Level', match.skillLevel),
                          _detailRow(
                            'Players',
                            '${match.playersJoined}/${match.totalPlayersRequired}',
                          ),
                          if (match.description.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            const Text(
                              'Description',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF94A3B8),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              match.description,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFFCBD5E1),
                              ),
                            ),
                          ],
                          const SizedBox(height: 14),
                          const Text(
                            'Participants',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: match.participantNames.map((name) {
                              return Chip(
                                label: Text(
                                  name,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.white,
                                  ),
                                ),
                                backgroundColor: const Color(0xFF0F1115),
                                side: const BorderSide(
                                  color: Color(0xFF2E3642),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: match.isCancelled
                        ? OutlinedButton(
                            onPressed: null,
                            child: const Text('Match Cancelled'),
                          )
                        : isCreator
                        ? OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(sheetCtx);
                              confirmCancel(context, state, match);
                            },
                            icon: const Icon(Icons.cancel_outlined, size: 18),
                            label: const Text('Cancel Match'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFF87171),
                              side: const BorderSide(color: Color(0xFFEF4444)),
                            ),
                          )
                        : isParticipant
                        ? OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(sheetCtx);
                              confirmLeave(context, state, match);
                            },
                            icon: const Icon(
                              Icons.exit_to_app_rounded,
                              size: 18,
                            ),
                            label: const Text('Leave Match'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFF87171),
                              side: const BorderSide(color: Color(0xFFEF4444)),
                            ),
                          )
                        : ElevatedButton.icon(
                            onPressed: match.isFull
                                ? null
                                : () {
                                    Navigator.pop(sheetCtx);
                                    handleJoin(context, state, match);
                                  },
                            icon: const Icon(
                              Icons.person_add_alt_1_rounded,
                              size: 18,
                            ),
                            label: Text(
                              match.isFull ? 'Match Full' : 'Join Match',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFCCFF00),
                              foregroundColor: const Color(0xFF0F172A),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
