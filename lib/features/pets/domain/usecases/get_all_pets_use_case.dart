import '../entities/pet.dart';
import '../repositories/pet_repository.dart';

class GetAllPetsUseCase {
  final PetRepository repository;
  GetAllPetsUseCase(this.repository);

  Future<List<Pet>> execute() async {
    return await repository.getAllPets();
  }
}
