/// Feature: Pets
/// Layer: Domain (Entities)
/// 
/// [Pet] is a pure business entity representing a pet in the system.
/// It is independent of any framework, library, or JSON serialization logic.
/// Follows the Clean Architecture principle of Domain Purity.
class Pet {
  /// Unique identifier of the pet (nullable for new pets).
  final int? id;
  
  /// The display name of the pet.
  final String nombre;
  
  /// The biological species (e.g., Dog, Cat).
  final String especie;
  
  /// The age of the pet in years.
  final int edad;
  
  /// A detailed description of the pet's personality or history.
  final String descripcion;
  
  /// A list of image URLs hosted on the server.
  final List<String> imagenes;
  
  /// Current status (e.g., "Disponible", "Adoptado").
  final String estado;
  
  /// Contact information for adoption inquiries.
  final String contacto;

  Pet({
    this.id,
    required this.nombre,
    required this.especie,
    required this.edad,
    required this.descripcion,
    required this.imagenes,
    required this.estado,
    required this.contacto,
  });
}
