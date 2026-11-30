import 'package:flutter/material.dart';

class EstadoVacio extends StatelessWidget {
  const EstadoVacio({
    super.key,
    required this.mensaje,
    this.icono = Icons.search_off_rounded,
    this.titulo,
  });

  final String mensaje;
  final IconData icono;
  final String? titulo;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: colores.primaryContainer.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Icon(icono, size: 40, color: colores.primary),
              ),
              const SizedBox(height: 20),
              if (titulo != null) ...[
                Text(
                  titulo!,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 8),
              ],
              Text(
                mensaje,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colores.onSurfaceVariant,
                      height: 1.55,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
