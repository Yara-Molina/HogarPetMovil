import '../entities/pet.dart';

/// Feature: Pets
/// Layer: Domain (Repository Interface)
abstract class PetRepository {
  Future<List<Pet>> getAllPets();
  
  /// In the API, register and update use multipart/form-data
  /// We pass an optional image path if a new photo is selected
  Future<Pet> addPet(Pet pet, String token, {String? imagePath});
  Future<Pet> updatePet(int id, Pet pet, String token, {String? imagePath});
  
  Future<void> deletePet(int id, String token);
}
