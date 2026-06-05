import '../../domain/entities/user.dart';

class UserModel extends User {
  UserModel({
    super.id,
    required super.email,
    super.nombre,
    super.token,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    // Intentamos obtener el token de diferentes campos comunes
    final token = json['token'] ?? json['access_token'] ?? json['token_access'];
    
    return UserModel(
      id: json['id'],
      email: json['email'] ?? '',
      nombre: json['nombre'],
      token: token,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'nombre': nombre,
      'token': token,
    };
  }
}
