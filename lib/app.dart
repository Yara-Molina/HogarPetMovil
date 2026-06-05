import 'package:flutter/material.dart';
import 'package:hogar_pets/features/auth/presentation/views/login_view.dart';
import 'package:hogar_pets/features/auth/presentation/views/register_view.dart';
import 'package:hogar_pets/features/pets/presentation/views/pet_list_view.dart';
import 'package:hogar_pets/features/pets/presentation/views/pet_form_view.dart';
import 'package:hogar_pets/features/pets/domain/entities/pet.dart';


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hogar Pets',
      debugShowCheckedModeBanner: false,
      

      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.orange,
          primary: Colors.orange,
          secondary: Colors.brown,
        ),
      ),


      initialRoute: '/login',
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/login':
            return MaterialPageRoute(builder: (_) => const LoginView());
          case '/register':
            return MaterialPageRoute(builder: (_) => const RegisterView());
          case '/home':
            return MaterialPageRoute(builder: (_) => const PetListView());
          case '/pet-form':
            final pet = settings.arguments as Pet?;
            return MaterialPageRoute(builder: (_) => PetFormView(pet: pet));
          default:
            return MaterialPageRoute(builder: (_) => const LoginView());
        }
      },
    );
  }
}
