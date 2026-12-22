class UserProfile {
  const UserProfile({
    required this.id,
    required this.fullName,
    required this.email,
    this.hasPassword,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final id = json['user_id'];
    final name = json['full_name'];
    final email = json['email'];
    final hasPassword = json['has_password'];
    if (id is! int || name is! String || email is! String) {
      throw const FormatException('Invalid user profile');
    }
    return UserProfile(
      id: id,
      fullName: name,
      email: email,
      hasPassword: hasPassword is bool ? hasPassword : null,
    );
  }

  final int id;
  final String fullName;
  final String email;
  final bool? hasPassword;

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
