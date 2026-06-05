import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../../../../core/constants/api_constants.dart';
import '../models/pet_model.dart';

abstract class PetRemoteDataSource {
  Future<List<PetModel>> getAllPets();
  Future<PetModel> addPet(PetModel pet, String token, {String? imagePath});
  Future<PetModel> updatePet(int id, PetModel pet, String token, {String? imagePath});
  Future<void> deletePet(int id, String token);
}

class PetRemoteDataSourceImpl implements PetRemoteDataSource {
  final http.Client client;
  PetRemoteDataSourceImpl({required this.client});

  @override
  Future<List<PetModel>> getAllPets() async {
    final response = await client.get(Uri.parse('${ApiConstants.baseUrl}${ApiConstants.mascotasEndpoint}'));
    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.map((e) => PetModel.fromJson(e)).toList();
    } else {
      throw Exception('Error al obtener mascotas');
    }
  }

  @override
  Future<PetModel> addPet(PetModel pet, String token, {String? imagePath}) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.mascotasEndpoint}');
    final request = http.MultipartRequest('POST', uri);
    
    request.headers['Authorization'] = 'Bearer $token';
    
    request.fields['nombre'] = pet.nombre;
    request.fields['especie'] = pet.especie;
    request.fields['edad'] = pet.edad.toString();
    request.fields['descripcion'] = pet.descripcion;
    request.fields['estado'] = pet.estado;
    request.fields['contacto'] = pet.contacto;

    if (imagePath != null) {
      request.files.add(await http.MultipartFile.fromPath(
        'imagenes', 
        imagePath,
        contentType: MediaType('image', 'jpeg'),
      ));
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 201 || response.statusCode == 200) {
      return PetModel.fromJson(json.decode(response.body));
    } else if (response.statusCode == 401) {
      throw Exception('No autorizado');
    } else if (response.statusCode == 422) {
      final error = json.decode(response.body);
      throw Exception('Error de validación: ${error['detail']}');
    } else {
      throw Exception('Error al crear mascota: ${response.statusCode}');
    }
  }

  @override
  Future<PetModel> updatePet(int id, PetModel pet, String token, {String? imagePath}) async {
    // 1. Si no hay imagen nueva, enviamos JSON estándar (evita el error de decodificación en el backend)
    if (imagePath == null) {
      final response = await client.put(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.mascotasEndpoint}$id'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(pet.toJson()),
      );

      if (response.statusCode == 200) {
        return PetModel.fromJson(json.decode(response.body));
      } else {
        throw Exception('Error al actualizar (JSON): ${response.statusCode}');
      }
    }

    // 2. Si hay imagen, intentamos Multipart pero refinado
    final uri = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.mascotasEndpoint}$id');
    final request = http.MultipartRequest('PUT', uri);
    
    request.headers['Authorization'] = 'Bearer $token';
    
    // Solo enviamos los campos que FastAPI espera extraer
    request.fields['nombre'] = pet.nombre;
    request.fields['especie'] = pet.especie;
    request.fields['edad'] = pet.edad.toString();
    request.fields['descripcion'] = pet.descripcion;
    request.fields['estado'] = pet.estado;
    request.fields['contacto'] = pet.contacto;

    request.files.add(await http.MultipartFile.fromPath(
      'imagenes',
      imagePath,
      contentType: MediaType('image', 'jpeg'),
    ));

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      return PetModel.fromJson(json.decode(response.body));
    } else {
      throw Exception('Error al actualizar (Multipart): ${response.statusCode}');
    }
  }

  @override
  Future<void> deletePet(int id, String token) async {
    final response = await client.delete(
      Uri.parse('${ApiConstants.baseUrl}${ApiConstants.mascotasEndpoint}$id'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Error al eliminar mascota');
    }
  }
}
