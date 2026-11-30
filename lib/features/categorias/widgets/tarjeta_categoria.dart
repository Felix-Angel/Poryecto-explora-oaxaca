import 'package:flutter/material.dart';

import '../../../shared/widgets/widget_imagen_destino.dart';

class TarjetaCategoria extends StatelessWidget {
  const TarjetaCategoria({
    super.key,
    required this.nombre,
    required this.cantidadDestinos,
    required this.icono,
    required this.imagen,
    required this.onTap,
  });

  final String nombre;
  final int cantidadDestinos;
  final IconData icono;
  final String? imagen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  width: 76,
                  height: 76,
                  child: imagen != null
                      ? WidgetImagenDestino(
                          ruta: imagen!,
                          ancho: 76,
                          altura: 76,
                          proporcion: null,
                          radioBorde: 16,
                        )
                      : Container(
                          color: colores.primaryContainer.withValues(alpha: 0.55),
                          child: Icon(icono, color: colores.primary, size: 32),
                        ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nombre,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$cantidadDestinos ${cantidadDestinos == 1 ? 'destino' : 'destinos'}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colores.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: colores.surfaceContainerHighest.withValues(alpha: 0.35),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.chevron_right_rounded, color: colores.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
