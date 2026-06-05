import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/constants/api_constants.dart';
import '../models/user_model.dart';


class AuthService {
  final String _baseUrl = ApiConstants.baseUrl;


  Future<UserModel> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl${ApiConstants.loginEndpoint}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        return UserModel.fromJson(json.decode(response.body));
      } else if (response.statusCode == 401) {
        throw Exception('Credenciales incorrectas.');
      } else if (response.statusCode == 400) {
        throw Exception('Datos de login inválidos.');
      } else {
        throw Exception('Error en el login: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de red durante login: $e');
    }
  }


  Future<UserModel> register(String nombre, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl${ApiConstants.registerEndpoint}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'nombre': nombre,
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return UserModel.fromJson(json.decode(response.body));
      } else if (response.statusCode == 400) {
        throw Exception('El email ya está registrado o datos inválidos.');
      } else {
        throw Exception('Error en el registro: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de red durante registro: $e');
    }
  }
}
