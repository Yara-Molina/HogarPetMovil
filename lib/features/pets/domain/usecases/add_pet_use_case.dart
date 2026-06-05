import '../entities/pet.dart';
import '../repositories/pet_repository.dart';

class AddPetUseCase {
  final PetRepository repository;
  AddPetUseCase(this.repository);

  Future<Pet> execute(Pet pet, String token, {String? imagePath}) async {
    return await repository.addPet(pet, token, imagePath: imagePath);
  }
}
