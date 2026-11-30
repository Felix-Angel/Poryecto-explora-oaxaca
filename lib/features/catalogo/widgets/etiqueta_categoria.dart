import 'package:flutter/material.dart';

class EtiquetaCategoria extends StatelessWidget {
  const EtiquetaCategoria({super.key, required this.categoria});

  final String categoria;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: colores.primaryContainer.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: colores.primary.withValues(alpha: 0.08)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.local_offer_outlined, size: 14, color: colores.primary),
          const SizedBox(width: 6),
          Text(
            categoria,
            style: TextStyle(
              color: colores.primary,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
