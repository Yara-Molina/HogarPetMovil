import 'package:flutter/material.dart';
import 'dart:collection';
import '../../domain/entities/pet.dart';
import '../../domain/usecases/get_all_pets_use_case.dart';
import '../../domain/usecases/add_pet_use_case.dart';
import '../../domain/usecases/update_pet_use_case.dart';
import '../../domain/usecases/delete_pet_use_case.dart';

class PetProvider extends ChangeNotifier {
  final GetAllPetsUseCase getAllPetsUseCase;
  final AddPetUseCase addPetUseCase;
  final UpdatePetUseCase updatePetUseCase;
  final DeletePetUseCase deletePetUseCase;

  PetProvider({
    required this.getAllPetsUseCase,
    required this.addPetUseCase,
    required this.updatePetUseCase,
    required this.deletePetUseCase,
  });

  final List<Pet> _pets = [];
  bool _isLoading = false;
  String? _errorMessage;

  UnmodifiableListView<Pet> get pets => UnmodifiableListView(_pets);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchPets() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await getAllPetsUseCase.execute();
      _pets.clear();
      _pets.addAll(results);
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> registerPet(Pet pet, String token, {String? imagePath}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final newPet = await addPetUseCase.execute(pet, token, imagePath: imagePath);
      _pets.add(newPet);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> editPet(int id, Pet pet, String token, {String? imagePath}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final updatedPet = await updatePetUseCase.execute(id, pet, token, imagePath: imagePath);
      final index = _pets.indexWhere((p) => p.id == id);
      if (index != -1) {
        _pets[index] = updatedPet;
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> removePet(int id, String token) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await deletePetUseCase.execute(id, token);
      _pets.removeWhere((p) => p.id == id);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
