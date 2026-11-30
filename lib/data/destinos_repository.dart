import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../core/network/api_config.dart';
import '../models/categoria_destino.dart';
import '../models/destino.dart';

class DestinosRepository {
  const DestinosRepository();

  static final http.Client _cliente = http.Client();
  static final ValueNotifier<List<Destino>?> _destinosCompartidos =
      ValueNotifier<List<Destino>?>(null);

  ValueListenable<List<Destino>?> get destinos => _destinosCompartidos;

  Future<List<Destino>> cargarDestinos({AssetBundle? bundle}) {
    if (bundle != null) {
      throw const DestinosCargaException(
        'El catálogo se obtiene desde la API; no se admite un AssetBundle.',
      );
    }
    return _obtenerDestinos();
  }

  Future<List<Destino>> buscarDestinos(String texto) {
    if (texto.trim().isEmpty) return cargarDestinos();
    return _obtenerDestinos(query: {'buscar': texto.trim()});
  }

  Future<List<Destino>> destinosPorCategoria(String categoria) =>
      _obtenerDestinos(query: {'categoria': categoria});

  Future<Destino> obtenerDestino(String id) async {
    final response = await _request(
      () => _cliente.get(
        ApiConfig.endpoint('/api/v1/destinos/${Uri.encodeComponent(id)}'),
      ),
    );
    _validarRespuesta(response, expectedStatus: 200);
    return Destino.fromJson(_decodificarObjeto(response.body));
  }

  Future<List<CategoriaDestino>> cargarCategorias() async {
    final response = await _request(
      () => _cliente.get(ApiConfig.endpoint('/api/v1/categorias')),
    );
    _validarRespuesta(response, expectedStatus: 200);
    final datos = jsonDecode(response.body);
    if (datos is! List) {
      throw const ApiException(
        'La API devolvió una lista de categorías inválida.',
      );
    }
    return List<CategoriaDestino>.unmodifiable(
      datos.map((elemento) {
        if (elemento is! Map<String, dynamic>) {
          throw const ApiException('Una categoría tiene un formato inválido.');
        }
        return CategoriaDestino.fromJson(elemento);
      }),
    );
  }

  Future<void> guardar(Destino destino, {required bool actualizar}) async {
    final uri = actualizar
        ? ApiConfig.endpoint(
            '/api/v1/destinos/${Uri.encodeComponent(destino.id)}',
          )
        : ApiConfig.endpoint('/api/v1/destinos');
    final response = await _request(
      () => actualizar
          ? _cliente.put(
              uri,
              headers: const {'Content-Type': 'application/json'},
              body: jsonEncode(destino.toJson()),
            )
          : _cliente.post(
              uri,
              headers: const {'Content-Type': 'application/json'},
              body: jsonEncode(destino.toJson()),
            ),
    );
    _validarRespuesta(response, expectedStatus: actualizar ? 200 : 201);
    final guardado = Destino.fromJson(_decodificarObjeto(response.body));
    final destinos = List<Destino>.of(_destinosCompartidos.value ?? const []);
    final indice = destinos.indexWhere((item) => item.id == guardado.id);
    if (indice == -1) {
      destinos.add(guardado);
    } else {
      destinos[indice] = guardado;
    }
    _destinosCompartidos.value = List<Destino>.unmodifiable(destinos);
  }

  Future<void> eliminar(String id) async {
    final response = await _request(
      () => _cliente.delete(
        ApiConfig.endpoint('/api/v1/destinos/${Uri.encodeComponent(id)}'),
      ),
    );
    _validarRespuesta(response, expectedStatus: 204);
    final destinos = _destinosCompartidos.value;
    if (destinos != null) {
      _destinosCompartidos.value = List<Destino>.unmodifiable(
        destinos.where((destino) => destino.id != id),
      );
    }
  }

  Future<List<Destino>> _obtenerDestinos({Map<String, String>? query}) async {
    try {
      final response = await _request(
        () => _cliente.get(
          ApiConfig.endpoint('/api/v1/destinos', queryParameters: query),
        ),
      );
      _validarRespuesta(response, expectedStatus: 200);
      final datos = jsonDecode(response.body);
      if (datos is! List) {
        throw const ApiException(
          'La API devolvió una lista de destinos inválida.',
        );
      }
      final destinos = List<Destino>.unmodifiable(
        datos.map((elemento) {
          if (elemento is! Map<String, dynamic>) {
            throw const ApiException('Un destino tiene un formato inválido.');
          }
          return Destino.fromJson(elemento);
        }),
      );
      _destinosCompartidos.value = destinos;
      return destinos;
    } on ApiException catch (error) {
      throw DestinosCargaException(error.mensaje, error);
    } on FormatException catch (error) {
      throw DestinosCargaException(
        'La respuesta de destinos no es JSON válido.',
        error,
      );
    }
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
      throw ApiException(_mensajeConexion(), error);
    }
  }

  String _mensajeConexion() =>
      'No se pudo conectar con ${ApiConfig.baseUrl}. Comprueba tu conexión, '
      'la dirección de la API y que el servicio esté disponible.';

  void _validarRespuesta(
    http.Response response, {
    required int expectedStatus,
  }) {
    if (response.statusCode == expectedStatus) return;
    var mensaje = 'La API respondió con el código ${response.statusCode}.';
    try {
      final cuerpo = _decodificarObjeto(response.body);
      final detalle = cuerpo['detail'];
      if (detalle is String && detalle.isNotEmpty) mensaje = detalle;
    } on FormatException {
      // El cuerpo puede venir vacío, por ejemplo, en una respuesta inesperada.
    }
    throw ApiException(mensaje, null, response.statusCode);
  }

  Map<String, dynamic> _decodificarObjeto(String body) {
    final decodificado = jsonDecode(body);
    if (decodificado is! Map<String, dynamic>) {
      throw const FormatException('Se esperaba un objeto JSON.');
    }
    return decodificado;
  }
}

class ApiException implements Exception {
  const ApiException(this.mensaje, [this.causa, this.statusCode]);

  final String mensaje;
  final Object? causa;
  final int? statusCode;

  @override
  String toString() => mensaje;
}

class DestinosCargaException extends ApiException {
  const DestinosCargaException(super.mensaje, [super.causa]);
}
