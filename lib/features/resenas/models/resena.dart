class Resena {
  const Resena({
    required this.id,
    required this.destinoId,
    required this.nombre,
    required this.comentario,
    required this.calificacion,
    required this.fecha,
  });

  final int id;
  final String destinoId;
  final String nombre;
  final String comentario;
  final int calificacion;
  final DateTime fecha;

  factory Resena.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final destinoId = json['destino_id'];
    final nombre = json['nombre'];
    final comentario = json['comentario'];
    final calificacion = json['calificacion'];
    final fecha = json['creada_en'];
    if (id is! num ||
        destinoId is! String ||
        nombre is! String ||
        comentario is! String ||
        calificacion is! num ||
        fecha is! String) {
      throw const FormatException('La reseña recibida tiene un formato inválido.');
    }
    return Resena(
      id: id.toInt(),
      destinoId: destinoId,
      nombre: nombre,
      comentario: comentario,
      calificacion: calificacion.toInt(),
      fecha: DateTime.parse(fecha),
    );
  }
}
