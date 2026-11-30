import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/network/api_config.dart';
import '../../data/destinos_repository.dart';
import 'models/resena.dart';

class ResenasRepository {
  const ResenasRepository();

  static final http.Client _cliente = http.Client();

  Future<List<Resena>> cargarResenas(String destinoId) async {
    final response = await _request(
      () => _cliente.get(
        ApiConfig.endpoint(
          '/api/v1/destinos/${Uri.encodeComponent(destinoId)}/resenas',
        ),
      ),
    );
    _validarStatus(response, 200);
    final datos = jsonDecode(response.body);
    if (datos is! List) {
      throw const ApiException(
        'La API devolvió una lista de reseñas inválida.',
      );
    }
    return List<Resena>.unmodifiable(
      datos.map((elemento) {
        if (elemento is! Map<String, dynamic>) {
          throw const ApiException('Una reseña tiene un formato inválido.');
        }
        return Resena.fromJson(elemento);
      }),
    );
  }

  Future<Resena> crearResena({
    required String destinoId,
    required String nombre,
    required String comentario,
    required int calificacion,
  }) async {
    final response = await _request(
      () => _cliente.post(
        ApiConfig.endpoint(
          '/api/v1/destinos/${Uri.encodeComponent(destinoId)}/resenas',
        ),
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode({
          'nombre': nombre,
          'comentario': comentario,
          'calificacion': calificacion,
        }),
      ),
    );
    _validarStatus(response, 201);
    return Resena.fromJson(_decodificarObjeto(response.body));
  }

  Future<http.Response> _request(
    Future<http.Response> Function() enviar,
  ) async {
    try {
      return await enviar().timeout(const Duration(seconds: 45));
    } on TimeoutException {
      throw const ApiException(
        'La API tardó demasiado en responder. En Railway puede estar '
        'despertando; espera unos segundos e inténtalo de nuevo.',
      );
    } on http.ClientException catch (error) {
      throw ApiException(
        'No se pudo conectar con ${ApiConfig.baseUrl}. Comprueba tu conexión, '
        'la dirección de la API y que el servicio esté disponible.',
        error,
      );
    }
  }

  void _validarStatus(http.Response response, int esperado) {
    if (response.statusCode == esperado) return;
    var mensaje = 'La API respondió con el código ${response.statusCode}.';
    try {
      final detail = _decodificarObjeto(response.body)['detail'];
      if (detail is String && detail.isNotEmpty) mensaje = detail;
    } on FormatException {
      // Mantiene el mensaje de estado si la respuesta no incluye JSON.
    }
    throw ApiException(mensaje, null, response.statusCode);
  }

  Map<String, dynamic> _decodificarObjeto(String body) {
    final dato = jsonDecode(body);
    if (dato is! Map<String, dynamic>) {
      throw const FormatException('Se esperaba un objeto JSON.');
    }
    return dato;
  }
}
