import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/destinos_repository.dart';
import '../../../shared/widgets/widget_imagen_destino.dart';
import '../../acerca_de/pages/pantalla_acerca_de.dart';
import '../../administracion/pages/pantalla_administracion_destinos.dart';
import '../../catalogo/pages/pantalla_catalogo.dart';
import '../../categorias/pages/pantalla_categorias.dart';
import '../../favoritos/pages/pantalla_favoritos.dart';

class PantallaInicio extends StatelessWidget {
  const PantallaInicio({
    super.key,
    this.repository = const DestinosRepository(),
  });

  final DestinosRepository repository;

  void _abrir(BuildContext context, Widget pantalla) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => pantalla));
  }

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _HeroHeader(
              repository: repository,
              onAbrir: (p) => _abrir(context, p),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _EtiquetaSeccion(texto: 'EXPLORA'),
                  const SizedBox(height: 10),
                  Text(
                    '¿Qué quieres descubrir?',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Encuentra tu próximo destino en Oaxaca.',
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: colores.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            sliver: SliverToBoxAdapter(
              child: _AccionPrincipal(
                icono: Icons.map_rounded,
                titulo: 'Catálogo de destinos',
                detalle: 'Todos los lugares turísticos disponibles',
                color: colores.primary,
                onTap: () =>
                    _abrir(context, PantallaCatalogo(repository: repository)),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(
                    child: _AccionCompacta(
                      icono: Icons.grid_view_rounded,
                      titulo: 'Categorías',
                      color: AppTheme.maiz,
                      onTap: () => _abrir(
                        context,
                        PantallaCategorias(repository: repository),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _AccionCompacta(
                      icono: Icons.favorite_rounded,
                      titulo: 'Favoritos',
                      color: AppTheme.bugambilia,
                      onTap: () => _abrir(
                        context,
                        PantallaFavoritos(repository: repository),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 32, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _EtiquetaSeccion(texto: 'GESTIÓN'),
                  const SizedBox(height: 10),
                  Text(
                    'Más opciones',
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            sliver: SliverToBoxAdapter(
              child: _AccionPrincipal(
                icono: Icons.tune_rounded,
                titulo: 'Administrar destinos',
                detalle: 'Agregar, editar o eliminar lugares',
                color: AppTheme.terracota,
                onTap: () => _abrir(
                  context,
                  PantallaAdministracionDestinos(repository: repository),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
            sliver: SliverToBoxAdapter(
              child: _AccionPrincipal(
                icono: Icons.info_outline_rounded,
                titulo: 'Acerca del proyecto',
                detalle: 'Conoce más sobre Explora Oaxaca',
                color: AppTheme.turquesa,
                onTap: () => _abrir(context, const PantallaAcercaDe()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({required this.repository, required this.onAbrir});
  final DestinosRepository repository;
  final void Function(Widget) onAbrir;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 420,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const WidgetImagenDestino(
            ruta: 'https://traveltooaxaca.com/wp-content/uploads/2022/06/hierve-el-agua-FEAURED.jpg',
            proporcion: null,
            radioBorde: 0,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x33000000),
                  Color(0x00000000),
                  Color(0x55000000),
                  Color(0xE6000000),
                ],
                stops: [0.0, 0.3, 0.55, 1.0],
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.explore_rounded,
                            color: Colors.white.withValues(alpha: 0.95),
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Explora Oaxaca',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              letterSpacing: -0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    _BotonHero(
                      icono: Icons.favorite_border_rounded,
                      onTap: () =>
                          onAbrir(PantallaFavoritos(repository: repository)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 36,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.maiz.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Text(
                    'NATURALEZA · CULTURA · HISTORIA',
                    style: TextStyle(
                      color: AppTheme.tinta,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Descubre\nOaxaca',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 48,
                    fontWeight: FontWeight.w800,
                    height: 1.0,
                    letterSpacing: -1.5,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Paisajes, historia y experiencias inolvidables\nen el corazón del sur de México.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () =>
                      onAbrir(PantallaCatalogo(repository: repository)),
                  icon: const Icon(Icons.arrow_forward_rounded, size: 20),
                  label: const Text('Comenzar a explorar'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppTheme.verdeOscuro,
                    minimumSize: const Size(0, 52),
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BotonHero extends StatelessWidget {
  const _BotonHero({required this.icono, required this.onTap});
  final IconData icono;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.15),
      shape: CircleBorder(
        side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icono, color: Colors.white, size: 22),
        ),
      ),
    );
  }
}

class _EtiquetaSeccion extends StatelessWidget {
  const _EtiquetaSeccion({required this.texto});
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Text(
      texto,
      style: TextStyle(
        color: Theme.of(context).colorScheme.primary,
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.5,
      ),
    );
  }
}

class _AccionPrincipal extends StatelessWidget {
  const _AccionPrincipal({
    required this.icono,
    required this.titulo,
    required this.detalle,
    required this.color,
    required this.onTap,
  });
  final IconData icono;
  final String titulo;
  final String detalle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icono, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      detalle,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colores.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: colores.surfaceContainerHighest.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 18,
                  color: colores.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccionCompacta extends StatelessWidget {
  const _AccionCompacta({
    required this.icono,
    required this.titulo,
    required this.color,
    required this.onTap,
  });
  final IconData icono;
  final String titulo;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icono, color: color, size: 24),
              ),
              const SizedBox(height: 16),
              Text(
                titulo,
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Icon(
                Icons.arrow_forward_rounded,
                size: 16,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
