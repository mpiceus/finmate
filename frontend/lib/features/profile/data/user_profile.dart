class UserProfile {
  const UserProfile({
    required this.id,
    required this.fullName,
    required this.email,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final id = json['user_id'];
    final name = json['full_name'];
    final email = json['email'];
    if (id is! int || name is! String || email is! String) {
      throw const FormatException('Invalid user profile');
    }
    return UserProfile(id: id, fullName: name, email: email);
  }

  final int id;
  final String fullName;
  final String email;

  String get initials {
    final words = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (words.isEmpty) return '?';
    return (words.length == 1
            ? words.first[0]
            : '${words.first[0]}${words.last[0]}')
        .toUpperCase();
  }
}
