import '../entities/pet.dart';


abstract class PetRepository {
  Future<List<Pet>> getAllPets();
  

  Future<Pet> addPet(Pet pet, String token, {String? imagePath});
  Future<Pet> updatePet(int id, Pet pet, String token, {String? imagePath});
  
  Future<void> deletePet(int id, String token);
}
