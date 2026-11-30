import 'package:flutter/material.dart';

import '../../../data/destinos_repository.dart';
import '../../../models/categoria_destino.dart';
import '../../../models/destino.dart';
import '../../../shared/widgets/widget_encabezado_seccion.dart';
import '../../catalogo/pages/pantalla_detalle_destino.dart';
import '../../catalogo/widgets/estado_carga.dart';
import '../../catalogo/widgets/estado_vacio.dart';
import '../../favoritos/pages/pantalla_favoritos.dart';
import '../widgets/tarjeta_categoria.dart';

class PantallaCategorias extends StatefulWidget {
  const PantallaCategorias({
    super.key,
    this.repository = const DestinosRepository(),
  });
  final DestinosRepository repository;

  @override
  State<PantallaCategorias> createState() => _PantallaCategoriasState();
}

class _PantallaCategoriasState extends State<PantallaCategorias> {
  late Future<List<CategoriaDestino>> _categorias;

  @override
  void initState() {
    super.initState();
    _categorias = widget.repository.cargarCategorias();
  }

  IconData _icono(String categoria) {
    switch (categoria.toLowerCase()) {
      case 'formación natural':
        return Icons.landscape_outlined;
      case 'zona arqueológica':
        return Icons.account_balance_outlined;
      case 'templo histórico':
        return Icons.church_outlined;
      default:
        return Icons.place_outlined;
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Categorías'),
          actions: [
            IconButton(
              tooltip: 'Ver favoritos',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PantallaFavoritos(repository: widget.repository),
                ),
              ),
              icon: const Icon(Icons.favorite_border_rounded),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: WidgetEncabezadoSeccion(
                  titulo: 'Explora por categoría',
                  subtitulo: 'Elige un tipo de lugar y descubre sus destinos.',
                  icono: Icons.grid_view_outlined,
                ),
              ),
              Expanded(
                child: FutureBuilder<List<CategoriaDestino>>(
                  future: _categorias,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const EstadoCarga(mensaje: 'Cargando categorías...');
                    }
                    if (snapshot.hasError) {
                      return EstadoVacio(
                        titulo: 'No se pudieron cargar las categorías',
                        mensaje: snapshot.error.toString(),
                        icono: Icons.cloud_off_outlined,
                      );
                    }
                    final categorias = snapshot.data ?? const <CategoriaDestino>[];
                    if (categorias.isEmpty) {
                      return const EstadoVacio(
                        titulo: 'Sin categorías',
                        mensaje: 'Todavía no hay destinos disponibles.',
                        icono: Icons.category_outlined,
                      );
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      itemCount: categorias.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final categoria = categorias[index];
                        return TarjetaCategoria(
                          nombre: categoria.categoria,
                          cantidadDestinos: categoria.cantidadDestinos,
                          icono: _icono(categoria.categoria),
                          imagen: null,
                          onTap: () => showModalBottomSheet<void>(
                            context: context,
                            showDragHandle: true,
                            isScrollControlled: true,
                            backgroundColor: Theme.of(context).colorScheme.surface,
                            builder: (_) => _ContenidoCategoria(
                              repository: widget.repository,
                              categoria: categoria,
                              icono: _icono(categoria.categoria),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
}

class _ContenidoCategoria extends StatefulWidget {
  const _ContenidoCategoria({
    required this.repository,
    required this.categoria,
    required this.icono,
  });
  final DestinosRepository repository;
  final CategoriaDestino categoria;
  final IconData icono;

  @override
  State<_ContenidoCategoria> createState() => _ContenidoCategoriaState();
}

class _ContenidoCategoriaState extends State<_ContenidoCategoria> {
  late Future<List<Destino>> _destinos;

  @override
  void initState() {
    super.initState();
    _destinos = widget.repository.destinosPorCategoria(widget.categoria.categoria);
  }

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.72,
        child: FutureBuilder<List<Destino>>(
          future: _destinos,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const EstadoCarga(mensaje: 'Cargando destinos...');
            }
            if (snapshot.hasError) {
              return EstadoVacio(
                titulo: 'No se pudieron cargar los destinos',
                mensaje: snapshot.error.toString(),
                icono: Icons.cloud_off_outlined,
              );
            }
            final destinos = snapshot.data ?? const <Destino>[];
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: colores.primaryContainer.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(widget.icono, color: colores.primary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.categoria.categoria,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            Text(
                              '${destinos.length} ${destinos.length == 1 ? 'destino disponible' : 'destinos disponibles'}',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colores.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: destinos.isEmpty
                      ? const EstadoVacio(
                          titulo: 'Sin destinos',
                          mensaje: 'No hay lugares en esta categoría.',
                          icono: Icons.place_outlined,
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: destinos.length,
                          separatorBuilder: (_, _) => const Divider(height: 1, indent: 72),
                          itemBuilder: (context, index) {
                            final destino = destinos[index];
                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                              leading: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: colores.primaryContainer.withValues(alpha: 0.45),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(Icons.place_outlined, color: colores.primary),
                              ),
                              title: Text(destino.nombre),
                              subtitle: Text(destino.municipio),
                              trailing: Icon(Icons.chevron_right_rounded, color: colores.onSurfaceVariant),
                              onTap: () {
                                Navigator.of(context).pop();
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => PantallaDetalleDestino(
                                      destino: destino,
                                      repository: widget.repository,
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
