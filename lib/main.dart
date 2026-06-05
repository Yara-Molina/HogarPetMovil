import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;

// Feature: Auth
import 'package:hogar_pets/features/auth/domain/usecases/login_use_case.dart';
import 'package:hogar_pets/features/auth/domain/usecases/register_use_case.dart';
import 'package:hogar_pets/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:hogar_pets/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:hogar_pets/features/auth/presentation/providers/auth_provider.dart';

// Feature: Pets
import 'package:hogar_pets/features/pets/domain/usecases/get_all_pets_use_case.dart';
import 'package:hogar_pets/features/pets/domain/usecases/add_pet_use_case.dart';
import 'package:hogar_pets/features/pets/domain/usecases/update_pet_use_case.dart';
import 'package:hogar_pets/features/pets/domain/usecases/delete_pet_use_case.dart';
import 'package:hogar_pets/features/pets/data/repositories/pet_repository_impl.dart';
import 'package:hogar_pets/features/pets/data/datasources/pet_remote_data_source.dart';
import 'package:hogar_pets/features/pets/presentation/providers/pet_provider.dart';

// App Root
import 'package:hogar_pets/app.dart';

void main() {
  // --- INYECCIÓN DE DEPENDENCIAS MANUAL ---
  final httpClient = http.Client();

  // Auth Dependency Graph
  final authDataSource = AuthRemoteDataSourceImpl(client: httpClient);
  final authRepository = AuthRepositoryImpl(remoteDataSource: authDataSource);
  final loginUseCase = LoginUseCase(authRepository);
  final registerUseCase = RegisterUseCase(authRepository);

  // Pets Dependency Graph
  final petDataSource = PetRemoteDataSourceImpl(client: httpClient);
  final petRepository = PetRepositoryImpl(remoteDataSource: petDataSource);
  final getAllPetsUseCase = GetAllPetsUseCase(petRepository);
  final addPetUseCase = AddPetUseCase(petRepository);
  final updatePetUseCase = UpdatePetUseCase(petRepository);
  final deletePetUseCase = DeletePetUseCase(petRepository);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(
            loginUseCase: loginUseCase,
            registerUseCase: registerUseCase,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => PetProvider(
            getAllPetsUseCase: getAllPetsUseCase,
            addPetUseCase: addPetUseCase,
            updatePetUseCase: updatePetUseCase,
            deletePetUseCase: deletePetUseCase,
          ),
        ),
      ],
      child: const MyApp(),
    ),
  );
}
