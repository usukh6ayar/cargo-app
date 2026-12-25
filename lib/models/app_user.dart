enum UserRole { user, admin }

class AppUser {
  final int id;
  final String name;
  final String phone;
  final UserRole role;

  const AppUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
  });

  bool get isAdmin => role == UserRole.admin;

  // password_hash, salt-iig model-d avahgui, zovhon repository mednee
  factory AppUser.fromMap(Map<String, Object?> map) => AppUser(
    id: map['id'] as int,
    name: map['name'] as String,
    phone: map['phone'] as String,
    role: UserRole.values.byName(map['role'] as String),
  );
}
