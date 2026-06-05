import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/pet.dart';
import '../providers/pet_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/presentation/widgets/custom_text_form_field.dart';

class PetFormView extends StatefulWidget {
  final Pet? pet;

  const PetFormView({super.key, this.pet});

  @override
  State<PetFormView> createState() => _PetFormViewState();
}

class _PetFormViewState extends State<PetFormView> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _nombreController;
  late TextEditingController _especieController;
  late TextEditingController _edadController;
  late TextEditingController _descripcionController;
  late TextEditingController _contactoController;
  
  String _estado = 'Disponible';
  File? _selectedImage;
  String? _currentImageUrl;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(text: widget.pet?.nombre);
    _especieController = TextEditingController(text: widget.pet?.especie);
    _edadController = TextEditingController(text: widget.pet?.edad.toString() ?? '');
    _descripcionController = TextEditingController(text: widget.pet?.descripcion);
    
    if (widget.pet?.imagenes.isNotEmpty ?? false) {
      _currentImageUrl = widget.pet!.imagenes.first;
    }
    
    _contactoController = TextEditingController(text: widget.pet?.contacto);
    if (widget.pet != null) _estado = widget.pet!.estado;
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _especieController.dispose();
    _edadController.dispose();
    _descripcionController.dispose();
    _contactoController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  void _handleSave() async {
    if (_formKey.currentState!.validate()) {
      final petProvider = context.read<PetProvider>();
      final authProvider = context.read<AuthProvider>();
      
      final token = authProvider.currentUser?.token;

      if (token == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error: Sesión no válida.')),
        );
        return;
      }

      if (_selectedImage == null && widget.pet == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Por favor, selecciona una imagen para la mascota.')),
        );
        return;
      }

      final petData = Pet(
        id: widget.pet?.id,
        nombre: _nombreController.text,
        especie: _especieController.text,
        edad: int.tryParse(_edadController.text) ?? 0,
        descripcion: _descripcionController.text,
        imagenes: widget.pet?.imagenes ?? [], // Keep existing if no new one
        estado: _estado,
        contacto: _contactoController.text,
      );

      bool success;
      if (widget.pet == null) {
        success = await petProvider.registerPet(
          petData, 
          token, 
          imagePath: _selectedImage?.path
        );
      } else {
        success = await petProvider.editPet(
          widget.pet!.id!, 
          petData, 
          token,
          imagePath: _selectedImage?.path
        );
      }

      if (success && mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.pet == null ? 'Mascota agregada' : 'Mascota actualizada')),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(petProvider.errorMessage ?? 'Error al guardar')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final petProvider = context.watch<PetProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.pet == null ? 'Nueva Mascota' : 'Editar Mascota'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Image Picker Section
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.orange.shade200),
                  ),
                  child: _selectedImage != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(_selectedImage!, fit: BoxFit.cover),
                        )
                      : (_currentImageUrl != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(_currentImageUrl!, fit: BoxFit.cover),
                            )
                          : const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_a_photo, size: 50, color: Colors.orange),
                                SizedBox(height: 8),
                                Text('Subir Foto de Mascota'),
                              ],
                            )),
                ),
              ),
              const SizedBox(height: 24),
              CustomTextFormField(
                controller: _nombreController,
                label: 'Nombre',
                icon: Icons.badge,
                validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null,
              ),
              const SizedBox(height: 16),
              CustomTextFormField(
                controller: _especieController,
                label: 'Especie',
                icon: Icons.category,
                validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null,
              ),
              const SizedBox(height: 16),
              CustomTextFormField(
                controller: _edadController,
                label: 'Edad',
                icon: Icons.calendar_today,
                validator: (v) => int.tryParse(v ?? '') == null ? 'Número inválido' : null,
              ),
              const SizedBox(height: 16),
              CustomTextFormField(
                controller: _descripcionController,
                label: 'Descripción',
                icon: Icons.description,
                validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null,
              ),
              const SizedBox(height: 16),
              CustomTextFormField(
                controller: _contactoController,
                label: 'Contacto',
                icon: Icons.contact_phone,
                validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null,
              ),
              const SizedBox(height: 24),
              DropdownButtonFormField<String>(
                initialValue: _estado,
                decoration: const InputDecoration(labelText: 'Estado', border: OutlineInputBorder()),
                items: const [
                  DropdownMenuItem(value: 'Disponible', child: Text('Disponible')),
                  DropdownMenuItem(value: 'Adoptado', child: Text('Adoptado')),
                  DropdownMenuItem(value: 'En Proceso', child: Text('En Proceso')),
                ],
                onChanged: (v) => setState(() => _estado = v ?? 'Disponible'),
              ),
              const SizedBox(height: 32),
              petProvider.isLoading
                  ? const CircularProgressIndicator()
                  : SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _handleSave,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('GUARDAR MASCOTA'),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
