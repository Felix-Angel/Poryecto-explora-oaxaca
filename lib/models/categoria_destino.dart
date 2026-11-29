class CategoriaDestino {
  const CategoriaDestino({
    required this.categoria,
    required this.cantidadDestinos,
  });

  final String categoria;
  final int cantidadDestinos;

  factory CategoriaDestino.fromJson(Map<String, dynamic> json) {
    final categoria = json['categoria'];
    final cantidad = json['cantidad_destinos'];
    if (categoria is! String || cantidad is! num) {
      throw const FormatException('La categoría recibida tiene un formato inválido.');
    }
    return CategoriaDestino(
      categoria: categoria,
      cantidadDestinos: cantidad.toInt(),
    );
  }
}
