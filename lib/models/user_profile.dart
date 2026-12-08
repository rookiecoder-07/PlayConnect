/// Model representing the user's profile.
class UserProfile {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String favoriteSport;
  final String skillLevel; // 'Beginner', 'Intermediate', 'Advanced'
  final String bio;

  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.favoriteSport,
    required this.skillLevel,
    required this.bio,
  });

  UserProfile copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? favoriteSport,
    String? skillLevel,
    String? bio,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      favoriteSport: favoriteSport ?? this.favoriteSport,
      skillLevel: skillLevel ?? this.skillLevel,
      bio: bio ?? this.bio,
    );
  }

  // Deserializes a Firestore user document from `users/{uid}`.
  factory UserProfile.fromMap(Map<String, dynamic> data, String uid) {
    return UserProfile(
      id: uid,
      name: (data['name'] as String?) ?? '',
      email: (data['email'] as String?) ?? '',
      phone: (data['phone'] as String?) ?? '',
      favoriteSport: (data['favoriteSport'] as String?) ?? 'Cricket',
      skillLevel: (data['skillLevel'] as String?) ?? 'Intermediate',
      bio: (data['bio'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'favoriteSport': favoriteSport,
      'skillLevel': skillLevel,
      'bio': bio,
    };
  }
}
