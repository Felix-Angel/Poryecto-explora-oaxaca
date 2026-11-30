import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/destinos_repository.dart';
import '../../../models/destino.dart';
import '../../../shared/widgets/widget_imagen_destino.dart';
import '../../favoritos/favoritos_store.dart';
import '../../favoritos/pages/pantalla_favoritos.dart';
import '../../resenas/models/resena.dart';
import '../../resenas/pages/pantalla_resenas_destino.dart';
import '../../resenas/resenas_repository.dart';
import '../widgets/estado_carga.dart';
import '../widgets/estado_vacio.dart';
import '../widgets/etiqueta_categoria.dart';

class PantallaDetalleDestino extends StatefulWidget {
  const PantallaDetalleDestino({
    super.key,
    required this.destino,
    this.favoritos,
    this.repository = const DestinosRepository(),
    this.resenasRepository = const ResenasRepository(),
  });

  final Destino destino;
  final FavoritosStore? favoritos;
  final DestinosRepository repository;
  final ResenasRepository resenasRepository;

  @override
  State<PantallaDetalleDestino> createState() => _PantallaDetalleDestinoState();
}

class _PantallaDetalleDestinoState extends State<PantallaDetalleDestino> {
  late Future<Destino> _destino;
  late Future<List<Resena>> _resenas;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  void _cargar() {
    _destino = widget.repository.obtenerDestino(widget.destino.id);
    _resenas = widget.resenasRepository.cargarResenas(widget.destino.id);
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.favoritos ?? FavoritosStore.instancia;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.destino.nombre,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          ValueListenableBuilder<Set<String>>(
            valueListenable: store.ids,
            builder: (context, ids, _) {
              final esFavorito = ids.contains(widget.destino.id);
              return IconButton(
                tooltip: esFavorito
                    ? 'Quitar de favoritos'
                    : 'Agregar a favoritos',
                onPressed: () => store.alternar(widget.destino.id),
                icon: Icon(
                  esFavorito
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: esFavorito ? AppTheme.bugambilia : null,
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Ver favoritos',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => PantallaFavoritos(
                  favoritos: store,
                  repository: widget.repository,
                ),
              ),
            ),
            icon: const Icon(Icons.bookmark_border_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: FutureBuilder<Destino>(
        future: _destino,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const EstadoCarga(mensaje: 'Cargando detalle...');
          }
          if (snapshot.hasError || snapshot.data == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const EstadoVacio(
                      titulo: 'No se pudo cargar el destino',
                      mensaje: 'Comprueba la conexión con la API e intenta nuevamente.',
                      icono: Icons.cloud_off_outlined,
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => setState(_cargar),
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            );
          }
          return _contenido(context, snapshot.data!);
        },
      ),
    );
  }

  Widget _contenido(BuildContext context, Destino destino) {
    final colores = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        _HeroDetalle(destino: destino),
        const SizedBox(height: 24),
        EtiquetaCategoria(categoria: destino.categoria),
        const SizedBox(height: 14),
        Text(
          destino.nombre,
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.5),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Icon(Icons.location_on_outlined, size: 18, color: colores.primary),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                '${destino.municipio}, ${destino.ubicacion}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colores.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        _DetalleSeccion(
          titulo: 'Descripción',
          contenido: destino.descripcion,
          icono: Icons.notes_rounded,
        ),
        if (destino.historia.trim().isNotEmpty)
          _DetalleSeccion(
            titulo: 'Historia e importancia cultural',
            contenido: destino.historia,
            icono: Icons.account_balance_outlined,
          ),
        if (destino.actividades.isNotEmpty)
          _DetalleLista(
            titulo: 'Actividades',
            elementos: destino.actividades,
            icono: Icons.local_activity_outlined,
          ),
        if (destino.recomendaciones.isNotEmpty)
          _DetalleLista(
            titulo: 'Recomendaciones',
            elementos: destino.recomendaciones,
            icono: Icons.tips_and_updates_outlined,
          ),
        const SizedBox(height: 24),
        Text(
          'Opiniones',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        _TarjetaResenas(
          resenas: _resenas,
          onTap: () async {
            await Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => PantallaResenasDestino(
                  destino: destino,
                  repository: widget.resenasRepository,
                ),
              ),
            );
            if (mounted) {
              setState(() {
                _resenas = widget.resenasRepository.cargarResenas(destino.id);
              });
            }
          },
        ),
      ],
    );
  }
}

class _HeroDetalle extends StatelessWidget {
  const _HeroDetalle({required this.destino});
  final Destino destino;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Stack(
        children: [
          WidgetImagenDestino(
            ruta: destino.imagen,
            altura: 320,
            ancho: double.infinity,
            proporcion: null,
            radioBorde: 0,
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.05),
                    Colors.black.withValues(alpha: 0.45),
                  ],
                  stops: const [0.45, 0.7, 1.0],
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            bottom: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.location_on, color: Colors.white, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    destino.municipio,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TarjetaResenas extends StatelessWidget {
  const _TarjetaResenas({required this.resenas, required this.onTap});
  final Future<List<Resena>> resenas;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: FutureBuilder<List<Resena>>(
            future: resenas,
            builder: (context, snapshot) {
              final lista = snapshot.data ?? const <Resena>[];
              final cargando = snapshot.connectionState != ConnectionState.done;
              final promedio = lista.isEmpty
                  ? null
                  : lista.fold<int>(0, (s, i) => s + i.calificacion) /
                        lista.length;
              return Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppTheme.maiz.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.star_rounded,
                      color: AppTheme.maiz,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cargando
                              ? 'Cargando opiniones...'
                              : promedio == null
                              ? 'Sé el primero en opinar'
                              : '${promedio.toStringAsFixed(1)} · ${lista.length} ${lista.length == 1 ? 'reseña' : 'reseñas'}',
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          snapshot.hasError
                              ? 'No se pudieron cargar las reseñas'
                              : 'Ver y compartir experiencias de visitantes',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colores.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: colores.onSurfaceVariant,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DetalleSeccion extends StatelessWidget {
  const _DetalleSeccion({
    required this.titulo,
    required this.contenido,
    required this.icono,
  });
  final String titulo;
  final String contenido;
  final IconData icono;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: colores.primaryContainer.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icono, color: colores.primary, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      titulo,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                contenido,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(height: 1.65, color: colores.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetalleLista extends StatelessWidget {
  const _DetalleLista({
    required this.titulo,
    required this.elementos,
    required this.icono,
  });
  final String titulo;
  final List<String> elementos;
  final IconData icono;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: colores.primaryContainer.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icono, color: colores.primary, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      titulo,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ...elementos.map(
                (elemento) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 2),
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: colores.secondaryContainer.withValues(
                            alpha: 0.7,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check_rounded,
                          size: 14,
                          color: colores.secondary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          elemento,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                height: 1.55,
                                color: colores.onSurfaceVariant,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
