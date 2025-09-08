class AppUser {
  final String id;
  final String email;
  final String role; // 'user' | 'admin'

  const AppUser({required this.id, required this.email, required this.role});

  Map<String, dynamic> toMap() => {'email': email, 'role': role};

  factory AppUser.fromMap(String id, Map<dynamic, dynamic> map) {
    final email = (map['email'] ?? '') as String;
    final role = (map['role'] ?? 'user') as String;
    return AppUser(id: id, email: email, role: role);
  }
}
