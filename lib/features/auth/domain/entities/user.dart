
class User {
  final int? id;
  final String email;
  final String? nombre;
  final String? token;

  User({
    this.id,
    required this.email,
    this.nombre,
    this.token,
  });
}
