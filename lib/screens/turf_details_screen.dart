import 'package:flutter/material.dart';
import '../models/turf.dart';
import '../state/app_state.dart';
import 'my_activity_screen.dart';

/// Screen displaying deep details for a chosen sports turf facility,
/// slot selection grid, and demo booking confirmation.
class TurfDetailsScreen extends StatefulWidget {
  final Turf turf;
  final AppState state;

  const TurfDetailsScreen({super.key, required this.turf, required this.state});

  @override
  State<TurfDetailsScreen> createState() => _TurfDetailsScreenState();
}

class _TurfDetailsScreenState extends State<TurfDetailsScreen> {
  // Holds currently selected time slot radio choice.
  String? _selectedSlot;

  @override
  Widget build(BuildContext context) {
    final turf = widget.turf;
    final isFootball = turf.sport.toLowerCase() == 'football';
    // Fetches live set of slots reserved in the current app session for this facility.
    final bookedSlots = widget.state.getBookedSlotsForTurf(turf.id);

    return Scaffold(
      backgroundColor: const Color(0xFF0F1115),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Collapsible SliverAppBar with sport-branded vector banner.
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            backgroundColor: const Color(0xFF16191E),
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 20,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isFootball
                        ? [const Color(0xFF064E3B), const Color(0xFF0B192C)]
                        : [const Color(0xFF78350F), const Color(0xFF0B192C)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 30),
                      Icon(
                        isFootball
                            ? Icons.sports_soccer_rounded
                            : Icons.sports_cricket_rounded,
                        size: 56,
                        color: isFootball
                            ? const Color(0xFF34D399)
                            : const Color(0xFFFBBF24),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F172A).withAlpha(190),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${turf.sport.toUpperCase()} TURF',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                            color: isFootball
                                ? const Color(0xFF34D399)
                                : const Color(0xFFFBBF24),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Main details body
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title & Rating row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          turf.name,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E2228),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF2E3642)),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              size: 18,
                              color: Color(0xFFFACC15),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              turf.rating.toStringAsFixed(1),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Location
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: Color(0xFFCCFF00),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          turf.location,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Hourly Rate Box
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E2228),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFF2E3642)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Hourly Booking Rate',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF94A3B8),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          '₹${turf.hourlyPrice.toInt()} / hr',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFCCFF00),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Description
                  const Text(
                    'About this Venue',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    turf.description,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFFCBD5E1),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Amenities rendered with Wrap to prevent horizontal screen overflow.
                  const Text(
                    'Facility Amenities',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: turf.amenities.map((amenity) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A1F26),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFF2E3642)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.check_circle_outline,
                              size: 14,
                              color: Color(0xFFCCFF00),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              amenity,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  // Available Time Slots Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Select Time Slot',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        '${turf.availableSlots.length - bookedSlots.length} available',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFFA3E635),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Interactive Slot List:
                  // Checks bookedSlots; disables tap, applies strikethrough, and marks Reserved if booked.
                  ...turf.availableSlots.map((slot) {
                    final isBooked = bookedSlots.contains(slot);
                    final isSelected = _selectedSlot == slot;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: isBooked
                            ? const Color(0xFF181C22)
                            : isSelected
                            ? const Color(0xFFCCFF00).withAlpha(35)
                            : const Color(0xFF1E2228),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isBooked
                              ? const Color(0xFF262C36)
                              : isSelected
                              ? const Color(0xFFCCFF00)
                              : const Color(0xFF2E3642),
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: ListTile(
                          dense: true,
                          enabled: !isBooked,
                          leading: Icon(
                            isBooked
                                ? Icons.lock_outline_rounded
                                : isSelected
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            color: isBooked
                                ? const Color(0xFF64748B)
                                : isSelected
                                ? const Color(0xFFCCFF00)
                                : const Color(0xFF94A3B8),
                            size: 20,
                          ),
                          title: Text(
                            slot,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              color: isBooked
                                  ? const Color(0xFF64748B)
                                  : isSelected
                                  ? Colors.white
                                  : const Color(0xFFCBD5E1),
                              decoration: isBooked
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: isBooked
                                  ? const Color(0xFF2E3642)
                                  : isSelected
                                  ? const Color(0xFFCCFF00)
                                  : const Color(0xFF282F3A),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              isBooked
                                  ? 'Reserved'
                                  : isSelected
                                  ? 'Selected'
                                  : 'Available',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isBooked
                                    ? const Color(0xFF94A3B8)
                                    : isSelected
                                    ? const Color(0xFF0F172A)
                                    : const Color(0xFFA3E635),
                              ),
                            ),
                          ),
                          onTap: isBooked
                              ? null
                              : () {
                                  setState(() {
                                    _selectedSlot = slot;
                                  });
                                },
                        ),
                      ),
                    );
                  }),
                  const SizedBox(
                    height: 100,
                  ), // Bottom padding for sticky bottomSheet
                ],
              ),
            ),
          ),
        ],
      ),

      // Sticky Bottom Sheet with Price Summary and Booking CTA
      bottomSheet: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Color(0xFF16191E),
          border: Border(top: BorderSide(color: Color(0xFF2E3642), width: 1)),
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _selectedSlot == null
                          ? 'No slot selected'
                          : 'Selected: $_selectedSlot',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF94A3B8),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '₹${turf.hourlyPrice.toInt()}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFCCFF00),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: _selectedSlot == null
                    ? null
                    : () => _confirmBooking(context),
                icon: const Icon(Icons.bolt_rounded, size: 18),
                label: const Text('Book Demo Slot'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFCCFF00),
                  foregroundColor: const Color(0xFF0F172A),
                  disabledBackgroundColor: const Color(0xFF282F3A),
                  disabledForegroundColor: const Color(0xFF64748B),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Opens modal confirmation bottom sheet summarizing the demo reservation details.
  void _confirmBooking(BuildContext context) {
    if (_selectedSlot == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E2228),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        final maxHeight = MediaQuery.of(sheetContext).size.height * 0.85;
        bool isBooking = false;
        return StatefulBuilder(
          builder: (modalContext, setSheetState) {
            return SafeArea(
              top: false,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxHeight),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFCCFF00).withAlpha(35),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.confirmation_number_rounded,
                              color: Color(0xFFCCFF00),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                              'Confirm Booking',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Flexible(
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSummaryRow('Venue', widget.turf.name),
                              _buildSummaryRow('Sport', widget.turf.sport),
                              _buildSummaryRow('Time Slot', _selectedSlot!),
                              _buildSummaryRow(
                                'Total Amount',
                                '₹${widget.turf.hourlyPrice.toInt()} (No payment required)',
                              ),
                              _buildSummaryRow(
                                'Booked For',
                                widget.state.profile.name,
                              ),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0F1115),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: const Color(0xFF334155),
                                  ),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(
                                      Icons.info_outline,
                                      size: 16,
                                      color: Color(0xFF94A3B8),
                                    ),
                                    SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'No payment is collected now. Your slot will be reserved immediately.',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Color(0xFF94A3B8),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: isBooking
                                  ? null
                                  : () => Navigator.pop(sheetContext),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(
                                  color: Color(0xFF334155),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text('Cancel'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: isBooking
                                  ? null
                                  : () async {
                                      setSheetState(() => isBooking = true);
                                      await _executeBooking(
                                        context,
                                        sheetContext,
                                      );
                                      if (sheetContext.mounted) {
                                        setSheetState(() => isBooking = false);
                                      }
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFCCFF00),
                                foregroundColor: const Color(0xFF0F172A),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                elevation: 0,
                              ),
                              child: isBooking
                                  ? const SizedBox(
                                      height: 18,
                                      width: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Color(0xFF0F172A),
                                      ),
                                    )
                                  : const Text(
                                      'Confirm Booking',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // Executes state booking method and presents feedback SnackBar with direct Activity link.
  Future<void> _executeBooking(
    BuildContext parentContext,
    BuildContext sheetContext,
  ) async {
    final slot = _selectedSlot;
    if (slot == null) return;

    final result = await widget.state.bookSlot(turf: widget.turf, slot: slot);

    if (sheetContext.mounted) {
      Navigator.pop(sheetContext);
    }

    if (!parentContext.mounted) return;

    if (result.success) {
      setState(() {
        _selectedSlot = null;
      });

      ScaffoldMessenger.of(parentContext).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: const Color(0xFF15803D),
          action: SnackBarAction(
            label: 'View Activity',
            textColor: Colors.white,
            onPressed: () {
              Navigator.push(
                parentContext,
                MaterialPageRoute(
                  builder: (_) => MyActivityScreen(state: widget.state),
                ),
              );
            },
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(parentContext).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: const Color(0xFFB91C1C),
        ),
      );
    }
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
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
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
