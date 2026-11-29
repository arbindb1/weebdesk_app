import '../../network/json.dart';

class AuthUser {
  const AuthUser({required this.id, required this.name, required this.email});

  factory AuthUser.fromJson(Json json) => AuthUser(
    id: jsonInt(json['id']),
    name: json['name'] as String,
    email: json['email'] as String? ?? '',
  );

  final int id;
  final String name;
  final String email;

  Json toJson() => {'id': id, 'name': name, 'email': email};
}
