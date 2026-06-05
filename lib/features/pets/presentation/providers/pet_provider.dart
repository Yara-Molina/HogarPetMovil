import 'package:flutter/material.dart';
import 'dart:collection';
import '../../domain/entities/pet.dart';
import '../../domain/usecases/get_all_pets_use_case.dart';
import '../../domain/usecases/add_pet_use_case.dart';
import '../../domain/usecases/update_pet_use_case.dart';
import '../../domain/usecases/delete_pet_use_case.dart';

/// Feature: Pets
/// Layer: Presentation (ViewModel/Provider)
/// 
/// The [PetProvider] acts as the ViewModel in the MVVM pattern.
/// It coordinates UI events with Domain Use Cases and manages the state
/// following the Unidirectional Data Flow (UDF) principle.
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

  /// Internal mutable list of pets.
  final List<Pet> _pets = [];
  
  /// Global loading state for the feature.
  bool _isLoading = false;
  
  /// Stores the last error message from an operation.
  String? _errorMessage;

  /// Returns an immutable view of the pets list to protect the state.
  UnmodifiableListView<Pet> get pets => UnmodifiableListView(_pets);
  
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Fetches pets from the server and updates the state.
  Future<void> fetchPets() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await getAllPetsUseCase.execute();
      _pets.clear();
      _pets.addAll(results);
    } catch (e) {
      _errorMessage = _cleanErrorMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Registers a new pet and adds it to the local list if successful.
  Future<bool> registerPet(Pet pet, String token, {String? imagePath}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final newPet = await addPetUseCase.execute(pet, token, imagePath: imagePath);
      _pets.add(newPet);
      return true;
    } catch (e) {
      _errorMessage = _cleanErrorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Updates an existing pet on the server and local state.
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
      _errorMessage = _cleanErrorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Removes a pet by ID.
  Future<bool> removePet(int id, String token) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await deletePetUseCase.execute(id, token);
      _pets.removeWhere((p) => p.id == id);
      return true;
    } catch (e) {
      _errorMessage = _cleanErrorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Helper to remove technical prefixes from error messages.
  String _cleanErrorMessage(Object e) {
    return e.toString().replaceFirst('Exception: ', '');
  }
}
