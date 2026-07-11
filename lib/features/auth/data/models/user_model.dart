/// The authenticated user's public profile (from GET /api/auth/me).
class UserModel {
  final String id;
  final String name;
  final String email;

  const UserModel({required this.id, required this.name, required this.email});

  /// First letter of the name — used for the avatar placeholder.
  String get initial =>
      name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : '?';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] ?? json['_id']) as String,
      name: json['name'] as String,
      email: json['email'] as String,
    );
  }
}
