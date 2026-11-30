import 'package:flutter/material.dart';

import '../../../shared/widgets/widget_encabezado_seccion.dart';
import '../../../shared/widgets/widget_imagen_destino.dart';
import '../../favoritos/pages/pantalla_favoritos.dart';
import '../widgets/elemento_informacion.dart';

class PantallaAcercaDe extends StatelessWidget {
  const PantallaAcercaDe({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Acerca de'),
        actions: [
          IconButton(
            tooltip: 'Ver favoritos',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const PantallaFavoritos()),
            ),
            icon: const Icon(Icons.favorite_border_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: SizedBox(
                height: 220,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const WidgetImagenDestino(
                      ruta: 'https://tzmedia.b-cdn.net/media/images/mx/place/max/afb48af5594be5bbbea7ec17c9746b3a.jpg?1582270511',
                      proporcion: null,
                      radioBorde: 0,
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x05000000), Color(0xB3000000)],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 20,
                      bottom: 20,
                      right: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Explora Oaxaca',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Cultura, historia y naturaleza en un solo lugar.',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.9),
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const WidgetEncabezadoSeccion(
              titulo: 'Sobre el proyecto',
              subtitulo: 'Una aplicación para descubrir destinos turísticos de Oaxaca de forma clara y visual.',
              icono: Icons.explore_outlined,
            ),
            const SizedBox(height: 20),
            const ElementoInformacion(
              titulo: 'Objetivo',
              descripcion: 'Facilitar la exploración de destinos turísticos de Oaxaca mediante información organizada y accesible.',
              icono: Icons.flag_outlined,
            ),
            const ElementoInformacion(
              titulo: 'Qué puedes encontrar',
              descripcion: 'Un catálogo de destinos con municipio, categoría, descripción, historia, actividades y recomendaciones.',
              icono: Icons.place_outlined,
            ),
            const ElementoInformacion(
              titulo: 'Exploración por categorías',
              descripcion: 'Consulta los destinos agrupados por tipo de lugar para descubrir nuevas opciones fácilmente.',
              icono: Icons.grid_view_outlined,
            ),
            const ElementoInformacion(
              titulo: 'Información del proyecto',
              descripcion: 'El contenido mostrado depende de los datos registrados en el catálogo y la base de datos de la aplicación.',
              icono: Icons.info_outline_rounded,
            ),
          ],
        ),
      ),
    );
  }
}
