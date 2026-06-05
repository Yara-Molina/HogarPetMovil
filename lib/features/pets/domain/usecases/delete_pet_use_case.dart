import '../repositories/pet_repository.dart';

class DeletePetUseCase {
  final PetRepository repository;
  DeletePetUseCase(this.repository);

  Future<void> execute(int id, String token) async {
    return await repository.deletePet(id, token);
  }
}
