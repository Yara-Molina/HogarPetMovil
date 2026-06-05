import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pet_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../widgets/pet_card.dart';

class PetListView extends StatefulWidget {
  const PetListView({super.key});

  @override
  State<PetListView> createState() => _PetListViewState();
}

class _PetListViewState extends State<PetListView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PetProvider>().fetchPets();
    });
  }

  @override
  Widget build(BuildContext context) {
    final petProvider = context.watch<PetProvider>();
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hogar Pets'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              authProvider.logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
          )
        ],
      ),
      body: _buildBody(petProvider),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/pet-form');
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody(PetProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Error: ${provider.errorMessage}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => provider.fetchPets(),
              child: const Text('Reintentar'),
            )
          ],
        ),
      );
    }

    if (provider.pets.isEmpty) {
      return const Center(child: Text('No hay mascotas registradas.'));
    }

    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Mascotas en Adopción',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final pet = provider.pets[index];
                return PetCard(
                  pet: pet,
                  onEdit: () {
                    Navigator.pushNamed(context, '/pet-form', arguments: pet);
                  },
                  onDelete: () async {
                    if (pet.id != null) {
                      final authProvider = context.read<AuthProvider>();
                      final token = authProvider.currentUser?.token;
                      if (token != null) {
                        await provider.removePet(pet.id!, token);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Sesión no válida')),
                        );
                      }
                    }
                  },
                );
              },
              childCount: provider.pets.length,
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 80)),
      ],
    );
  }
}
