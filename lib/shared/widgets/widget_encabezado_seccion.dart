import 'package:flutter/material.dart';

class WidgetEncabezadoSeccion extends StatelessWidget {
  const WidgetEncabezadoSeccion({
    super.key,
    required this.titulo,
    this.subtitulo,
    this.icono,
  });

  final String titulo;
  final String? subtitulo;
  final IconData? icono;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final estilos = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icono != null) ...[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colores.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icono, color: colores.primary, size: 22),
          ),
          const SizedBox(height: 16),
        ],
        Text(
          titulo,
          style: estilos.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.2,
            letterSpacing: -0.4,
          ),
        ),
        if (subtitulo != null && subtitulo!.trim().isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            subtitulo!,
            style: estilos.bodyMedium?.copyWith(
              color: colores.onSurfaceVariant,
              height: 1.55,
            ),
          ),
        ],
      ],
    );
  }
}
