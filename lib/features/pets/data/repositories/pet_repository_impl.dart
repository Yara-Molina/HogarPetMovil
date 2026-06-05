import '../../domain/entities/pet.dart';
import '../../domain/repositories/pet_repository.dart';
import '../datasources/pet_remote_data_source.dart';
import '../models/pet_model.dart';

class PetRepositoryImpl implements PetRepository {
  final PetRemoteDataSource remoteDataSource;
  PetRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<Pet>> getAllPets() async {
    return await remoteDataSource.getAllPets();
  }

  @override
  Future<Pet> addPet(Pet pet, String token, {String? imagePath}) async {
    final model = PetModel.fromEntity(pet);
    return await remoteDataSource.addPet(model, token, imagePath: imagePath);
  }

  @override
  Future<Pet> updatePet(int id, Pet pet, String token, {String? imagePath}) async {
    final model = PetModel.fromEntity(pet);
    return await remoteDataSource.updatePet(id, model, token, imagePath: imagePath);
  }

  @override
  Future<void> deletePet(int id, String token) async {
    await remoteDataSource.deletePet(id, token);
  }
}
