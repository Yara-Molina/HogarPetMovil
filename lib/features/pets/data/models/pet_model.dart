import '../../domain/entities/pet.dart';

/// Feature: Pets
/// Layer: Data (Models)
class PetModel extends Pet {
  PetModel({
    super.id,
    required super.nombre,
    required super.especie,
    required super.edad,
    required super.descripcion,
    required super.imagenes,
    required super.estado,
    required super.contacto,
  });

  factory PetModel.fromJson(Map<String, dynamic> json) {
    return PetModel(
      id: json['id'],
      nombre: json['nombre'] ?? '',
      especie: json['especie'] ?? '',
      edad: json['edad'] ?? 0,
      descripcion: json['descripcion'] ?? '',
      // 1. Manejo seguro de array de strings
      imagenes: List<String>.from(json['imagenes'] ?? []),
      estado: json['estado'] ?? '',
      contacto: json['contacto'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'especie': especie,
      'edad': edad,
      'descripcion': descripcion,
      'imagenes': imagenes, // Se envía como List<String>
      'estado': estado,
      'contacto': contacto,
    };
  }

  factory PetModel.fromEntity(Pet pet) {
    return PetModel(
      id: pet.id,
      nombre: pet.nombre,
      especie: pet.especie,
      edad: pet.edad,
      descripcion: pet.descripcion,
      imagenes: pet.imagenes,
      estado: pet.estado,
      contacto: pet.contacto,
    );
  }
}
