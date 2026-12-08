/// Model representing a sports turf facility.
class Turf {
  final String id;
  final String name;
  final String location;
  final String sport; // 'Cricket' or 'Football'
  final double hourlyPrice;
  final double rating;
  final String description;
  final List<String> availableSlots;
  final List<String> amenities;

  const Turf({
    required this.id,
    required this.name,
    required this.location,
    required this.sport,
    required this.hourlyPrice,
    required this.rating,
    required this.description,
    required this.availableSlots,
    this.amenities = const [
      'Floodlights',
      'Parking',
      'Dugout',
      'Drinking Water',
    ],
  });

  Turf copyWith({
    String? id,
    String? name,
    String? location,
    String? sport,
    double? hourlyPrice,
    double? rating,
    String? description,
    List<String>? availableSlots,
    List<String>? amenities,
  }) {
    return Turf(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      sport: sport ?? this.sport,
      hourlyPrice: hourlyPrice ?? this.hourlyPrice,
      rating: rating ?? this.rating,
      description: description ?? this.description,
      availableSlots: availableSlots ?? this.availableSlots,
      amenities: amenities ?? this.amenities,
    );
  }
}
