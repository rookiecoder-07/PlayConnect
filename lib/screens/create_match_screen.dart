import 'package:flutter/material.dart';
import '../models/turf.dart';
import '../state/app_state.dart';

/// Form screen allowing a user to host a new sports match lobby.
/// Implements input validation, Material date/time pickers, and capacity sliders.
class CreateMatchScreen extends StatefulWidget {
  final AppState state;

  const CreateMatchScreen({super.key, required this.state});

  @override
  State<CreateMatchScreen> createState() => _CreateMatchScreenState();
}

class _CreateMatchScreenState extends State<CreateMatchScreen> {
  // GlobalKey manages form state validation across all child text fields.
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();

  Turf? _selectedTurf;
  String _selectedSport = 'Football';
  String _selectedSkillLevel = 'Intermediate';
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 18, minute: 0);
  int _totalPlayersRequired = 10;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final turfs = widget.state.turfs;
    if (turfs.isNotEmpty) {
      _selectedTurf = turfs.first;
      _selectedSport = turfs.first.sport;
      _locationController.text = '${turfs.first.name}, ${turfs.first.location}';
    }
  }

  @override
  void dispose() {
    // Explicitly disposes text controllers to avoid memory leaks.
    _titleController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // Opens Material DatePicker restricted to the next 30 days.
  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 30)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFCCFF00),
              onPrimary: Color(0xFF0F172A),
              surface: Color(0xFF1E2228),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  // Opens Material TimePicker configured with dark theme tokens.
  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFCCFF00),
              onPrimary: Color(0xFF0F172A),
              surface: Color(0xFF1E2228),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  // Validates form fields and creates new match lobby via shared state.
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _isSubmitting) return;

    setState(() => _isSubmitting = true);
    final formattedTime = _selectedTime.format(context);

    final res = await widget.state.createMatch(
      title: _titleController.text.trim(),
      sport: _selectedSport,
      turfId: _selectedTurf?.id ?? '',
      turfName: _selectedTurf?.name ?? _locationController.text.trim(),
      location: _locationController.text.trim(),
      date: _selectedDate,
      time: formattedTime,
      skillLevel: _selectedSkillLevel,
      description: _descriptionController.text.trim(),
      totalPlayersRequired: _totalPlayersRequired,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (res.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res.message),
          backgroundColor: const Color(0xFF15803D),
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res.message),
          backgroundColor: const Color(0xFFB91C1C),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
          'Host a Match',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Intro Card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E2228),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF2E3642)),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.sports_rounded,
                      color: Color(0xFFCCFF00),
                      size: 24,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Set up your game lobby. You will automatically be added as the match host.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFFCBD5E1),
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Match Title with validation check for empty input and minimum length.
              const Text(
                'Match Title',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'e.g. Saturday 6v6 Friendly Kickoff',
                  hintStyle: const TextStyle(color: Color(0xFF64748B)),
                  filled: true,
                  fillColor: const Color(0xFF1E2228),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF2E3642)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFFCCFF00),
                      width: 1.5,
                    ),
                  ),
                  prefixIcon: const Icon(Icons.title, color: Color(0xFF94A3B8)),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter a match title.';
                  }
                  if (val.trim().length < 5) {
                    return 'Title must be at least 5 characters.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),

              // Sport Selection
              const Text(
                'Sport',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildSportOption('Football', Icons.sports_soccer),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSportOption('Cricket', Icons.sports_cricket),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Turf Selection
              const Text(
                'Select Turf',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<Turf>(
                initialValue: _selectedTurf,
                dropdownColor: const Color(0xFF1E2228),
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFF1E2228),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF2E3642)),
                  ),
                  prefixIcon: const Icon(
                    Icons.stadium_outlined,
                    color: Color(0xFF94A3B8),
                  ),
                ),
                items: widget.state.turfs.map((turf) {
                  return DropdownMenuItem<Turf>(
                    value: turf,
                    child: Text(
                      '${turf.name} (${turf.sport})',
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (turf) {
                  if (turf == null) return;
                  setState(() {
                    _selectedTurf = turf;
                    _selectedSport = turf.sport;
                    _locationController.text = '${turf.name}, ${turf.location}';
                  });
                },
              ),
              const SizedBox(height: 18),

              // Location
              const Text(
                'Location / Venue',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _locationController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'e.g. Apex Arena, Koramangala',
                  hintStyle: const TextStyle(color: Color(0xFF64748B)),
                  filled: true,
                  fillColor: const Color(0xFF1E2228),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF2E3642)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFFCCFF00),
                      width: 1.5,
                    ),
                  ),
                  prefixIcon: const Icon(
                    Icons.location_on_outlined,
                    color: Color(0xFF94A3B8),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please specify the turf or area.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),

              // Date & Time pickers
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Date',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: _pickDate,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E2228),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFF2E3642),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today,
                                  size: 16,
                                  color: Color(0xFFCCFF00),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Time',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: _pickTime,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E2228),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFF2E3642),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.access_time_rounded,
                                  size: 16,
                                  color: Color(0xFFCCFF00),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _selectedTime.format(context),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Total Players Required Slider: dynamic integer adjustment with visual badge.
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Players Required',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFCCFF00).withAlpha(40),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$_totalPlayersRequired Players',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFCCFF00),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: const Color(0xFFCCFF00),
                  inactiveTrackColor: const Color(0xFF2E3642),
                  thumbColor: const Color(0xFFCCFF00),
                  overlayColor: const Color(0xFFCCFF00).withAlpha(50),
                ),
                child: Slider(
                  value: _totalPlayersRequired.toDouble(),
                  min: 4,
                  max: 22,
                  divisions: 18,
                  onChanged: (val) {
                    setState(() {
                      _totalPlayersRequired = val.round();
                    });
                  },
                ),
              ),
              const SizedBox(height: 18),

              // Skill Level
              const Text(
                'Skill Level',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ['Any', 'Beginner', 'Intermediate', 'Advanced'].map((
                  level,
                ) {
                  final isSel = _selectedSkillLevel == level;
                  return ChoiceChip(
                    label: Text(level),
                    selected: isSel,
                    selectedColor: const Color(0xFFCCFF00),
                    backgroundColor: const Color(0xFF1E2228),
                    labelStyle: TextStyle(
                      color: isSel ? const Color(0xFF0F172A) : Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                    onSelected: (_) =>
                        setState(() => _selectedSkillLevel = level),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),

              // Optional Description
              const Text(
                'Description (Optional)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descriptionController,
                maxLines: 2,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'e.g. Friendly 6v6, bring turf shoes & bibs',
                  hintStyle: const TextStyle(color: Color(0xFF64748B)),
                  filled: true,
                  fillColor: const Color(0xFF1E2228),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF2E3642)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFFCCFF00),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _isSubmitting ? null : _submit,
                  icon: _isSubmitting
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFF0F172A),
                          ),
                        )
                      : const Icon(Icons.check_circle_outline, size: 20),
                  label: Text(
                    _isSubmitting ? 'Creating...' : 'Create Match Lobby',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFCCFF00),
                    foregroundColor: const Color(0xFF0F172A),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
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

  Widget _buildSportOption(String sport, IconData icon) {
    final isSelected = _selectedSport == sport;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedSport = sport;
          if (sport == 'Football' && _totalPlayersRequired > 14) {
            _totalPlayersRequired = 10;
          } else if (sport == 'Cricket' && _totalPlayersRequired < 12) {
            _totalPlayersRequired = 14;
          }
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFCCFF00).withAlpha(35)
              : const Color(0xFF1E2228),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFCCFF00)
                : const Color(0xFF2E3642),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected
                  ? const Color(0xFFCCFF00)
                  : const Color(0xFF94A3B8),
            ),
            const SizedBox(width: 8),
            Text(
              sport,
              style: TextStyle(
                color: isSelected ? Colors.white : const Color(0xFF94A3B8),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
