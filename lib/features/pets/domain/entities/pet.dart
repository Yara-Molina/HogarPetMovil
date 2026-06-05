
class Pet {
  final int? id;
  final String nombre;
  final String especie;
  final int edad;
  final String descripcion;
  final List<String> imagenes;
  final String estado;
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
