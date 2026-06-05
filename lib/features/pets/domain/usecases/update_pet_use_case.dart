import '../entities/pet.dart';
import '../repositories/pet_repository.dart';

class UpdatePetUseCase {
  final PetRepository repository;
  UpdatePetUseCase(this.repository);

  Future<Pet> execute(int id, Pet pet, String token, {String? imagePath}) async {
    return await repository.updatePet(id, pet, token, imagePath: imagePath);
  }
}
