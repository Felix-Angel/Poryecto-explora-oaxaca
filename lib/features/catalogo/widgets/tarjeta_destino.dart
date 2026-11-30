import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/destino.dart';
import '../../../shared/widgets/widget_imagen_destino.dart';
import 'etiqueta_categoria.dart';

class TarjetaDestino extends StatelessWidget {
  const TarjetaDestino({
    super.key,
    required this.destino,
    required this.onTap,
    this.esFavorito = false,
    this.onAlternarFavorito,
  });

  final Destino destino;
  final VoidCallback onTap;
  final bool esFavorito;
  final VoidCallback? onAlternarFavorito;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 20, offset: const Offset(0, 8)),
        ],
      ),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  WidgetImagenDestino(
                    ruta: destino.imagen,
                    altura: 220,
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
                          colors: [Colors.transparent, Colors.transparent, Colors.black.withValues(alpha: 0.15)],
                          stops: const [0.0, 0.6, 1.0],
                        ),
                      ),
                    ),
                  ),
                  if (onAlternarFavorito != null)
                    Positioned(
                      top: 14,
                      right: 14,
                      child: _BotonFavorito(esFavorito: esFavorito, onTap: onAlternarFavorito!),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    EtiquetaCategoria(categoria: destino.categoria),
                    const SizedBox(height: 12),
                    Text(
                      destino.nombre,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                            letterSpacing: -0.3,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.location_on_rounded, size: 16, color: colores.primary),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${destino.municipio}, ${destino.ubicacion}',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: colores.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      destino.descripcion,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            height: 1.55,
                            color: colores.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: colores.primary.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Explorar destino', style: TextStyle(color: colores.primary, fontWeight: FontWeight.w700, fontSize: 13)),
                          const SizedBox(width: 6),
                          Icon(Icons.arrow_forward_rounded, size: 16, color: colores.primary),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BotonFavorito extends StatelessWidget {
  const _BotonFavorito({required this.esFavorito, required this.onTap});
  final bool esFavorito;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.95),
      borderRadius: BorderRadius.circular(14),
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(
            esFavorito ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            size: 20,
            color: esFavorito ? AppTheme.bugambilia : const Color(0xFF44514B),
          ),
        ),
      ),
    );
  }
}
