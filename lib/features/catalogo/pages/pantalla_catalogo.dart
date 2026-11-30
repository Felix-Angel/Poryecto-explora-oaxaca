import 'dart:async';

import 'package:flutter/material.dart';

import '../../../data/destinos_repository.dart';
import '../../../models/destino.dart';
import '../../../shared/widgets/widget_encabezado_seccion.dart';
import '../../favoritos/favoritos_store.dart';
import '../../favoritos/pages/pantalla_favoritos.dart';
import '../widgets/campo_busqueda.dart';
import '../widgets/estado_carga.dart';
import '../widgets/estado_vacio.dart';
import '../widgets/tarjeta_destino.dart';
import 'pantalla_detalle_destino.dart';

class PantallaCatalogo extends StatefulWidget {
  const PantallaCatalogo({super.key, this.repository = const DestinosRepository()});

  final DestinosRepository repository;

  @override
  State<PantallaCatalogo> createState() => _PantallaCatalogoState();
}

class _PantallaCatalogoState extends State<PantallaCatalogo> {
  late Future<List<Destino>> _destinos;
  String _busqueda = '';
  Timer? _temporizadorBusqueda;

  @override
  void initState() {
    super.initState();
    _destinos = widget.repository.cargarDestinos();
  }

  @override
  void dispose() {
    _temporizadorBusqueda?.cancel();
    super.dispose();
  }

  void _cargar() {
    setState(() {
      _destinos = _busqueda.trim().isEmpty
          ? widget.repository.cargarDestinos()
          : widget.repository.buscarDestinos(_busqueda);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catálogo'),
        actions: [
          IconButton(
            tooltip: 'Ver favoritos',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => PantallaFavoritos(repository: widget.repository)),
            ),
            icon: const Icon(Icons.favorite_border_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const WidgetEncabezadoSeccion(
                    titulo: 'Descubre Oaxaca',
                    subtitulo: 'Lugares naturales, históricos y culturales que te van a sorprender.',
                    icono: Icons.explore_outlined,
                  ),
                  const SizedBox(height: 20),
                  CampoBusqueda(
                    texto: _busqueda,
                    onChanged: (texto) {
                      setState(() => _busqueda = texto);
                      _temporizadorBusqueda?.cancel();
                      _temporizadorBusqueda = Timer(const Duration(milliseconds: 350), () {
                        if (!mounted) return;
                        _cargar();
                      });
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ValueListenableBuilder<Set<String>>(
                valueListenable: FavoritosStore.instancia.ids,
                builder: (context, favoritos, _) => FutureBuilder<List<Destino>>(
                  future: _destinos,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const EstadoCarga(mensaje: 'Cargando destinos...');
                    }
                    if (snapshot.hasError) {
                      final error = snapshot.error;
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              EstadoVacio(
                                icono: Icons.cloud_off_outlined,
                                titulo: 'No se pudieron cargar',
                                mensaje: error is DestinosCargaException
                                    ? error.mensaje
                                    : 'Comprueba la conexión con la API e intenta nuevamente.',
                              ),
                              const SizedBox(height: 8),
                              OutlinedButton.icon(
                                onPressed: _cargar,
                                icon: const Icon(Icons.refresh_rounded),
                                label: const Text('Reintentar'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    final destinos = snapshot.data ?? <Destino>[];
                    if (destinos.isEmpty) {
                      return const EstadoVacio(
                        titulo: 'Sin resultados',
                        mensaje: 'No encontramos destinos con esa búsqueda. Prueba con otro nombre o municipio.',
                      );
                    }
                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                          child: Row(
                            children: [
                              Text(
                                '${destinos.length} ${destinos.length == 1 ? 'destino' : 'destinos'}',
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: colores.onSurface,
                                    ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Container(height: 1, color: colores.outlineVariant),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: ListView.separated(
                            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                            itemCount: destinos.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 24),
                            itemBuilder: (context, index) {
                              final destino = destinos[index];
                              return TarjetaDestino(
                                destino: destino,
                                esFavorito: favoritos.contains(destino.id),
                                onAlternarFavorito: () => FavoritosStore.instancia.alternar(destino.id),
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => PantallaDetalleDestino(destino: destino, repository: widget.repository),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
