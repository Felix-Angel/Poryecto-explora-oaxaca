import 'package:flutter/material.dart';

import '../../../data/destinos_repository.dart';
import '../../../models/destino.dart';
import '../../../shared/widgets/widget_encabezado_seccion.dart';
import '../../../shared/widgets/widget_imagen_destino.dart';

class PantallaAdministracionDestinos extends StatefulWidget {
  const PantallaAdministracionDestinos({
    super.key,
    this.repository = const DestinosRepository(),
  });

  final DestinosRepository repository;

  @override
  State<PantallaAdministracionDestinos> createState() => _PantallaAdministracionDestinosState();
}

class _PantallaAdministracionDestinosState extends State<PantallaAdministracionDestinos> {
  late final Future<List<Destino>> _carga;

  @override
  void initState() {
    super.initState();
    _carga = widget.repository.cargarDestinos();
  }

  Future<void> _crearOEditar({Destino? destino}) async {
    final resultado = await _mostrarFormulario(context, destino: destino);
    if (resultado == null) return;
    try {
      await widget.repository.guardar(resultado, actualizar: destino != null);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo guardar el destino: $error')),
      );
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(destino == null ? 'Destino agregado.' : 'Destino actualizado.')),
    );
  }

  Future<void> _confirmarEliminacion(Destino destino) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar destino'),
        content: Text('¿Quieres eliminar "${destino.nombre}" del catálogo? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmar != true) return;
    try {
      await widget.repository.eliminar(destino.id);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo eliminar el destino: $error')),
      );
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Destino eliminado del catálogo.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Administrar destinos')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _crearOEditar,
        backgroundColor: colores.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Agregar destino'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: WidgetEncabezadoSeccion(
                titulo: 'Gestión del catálogo',
                subtitulo: 'Agrega, edita o elimina destinos. Los cambios se guardan en la API.',
                icono: Icons.edit_location_alt_outlined,
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Destino>>(
                future: _carga,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'No se pudo cargar el catálogo: ${snapshot.error}',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }
                  return ValueListenableBuilder<List<Destino>?>(
                    valueListenable: widget.repository.destinos,
                    builder: (context, destinosCompartidos, _) {
                      final destinos = destinosCompartidos ?? snapshot.data ?? [];
                      if (destinos.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.map_outlined, size: 48, color: colores.onSurfaceVariant),
                                const SizedBox(height: 12),
                                Text('No hay destinos', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                                const SizedBox(height: 4),
                                Text('Agrega el primer destino al catálogo.', style: TextStyle(color: colores.onSurfaceVariant)),
                              ],
                            ),
                          ),
                        );
                      }
                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                        itemCount: destinos.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final destino = destinos[index];
                          return Card(
                            clipBehavior: Clip.antiAlias,
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  WidgetImagenDestino(
                                    ruta: destino.imagen,
                                    ancho: 88,
                                    altura: 88,
                                    proporcion: null,
                                    radioBorde: 14,
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          destino.nombre,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          destino.municipio,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colores.onSurfaceVariant),
                                        ),
                                        const SizedBox(height: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: colores.primaryContainer.withValues(alpha: 0.45),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            destino.categoria,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(color: colores.primary, fontSize: 11, fontWeight: FontWeight.w700),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        tooltip: 'Editar destino',
                                        onPressed: () => _crearOEditar(destino: destino),
                                        style: IconButton.styleFrom(backgroundColor: colores.primaryContainer.withValues(alpha: 0.35)),
                                        icon: Icon(Icons.edit_outlined, color: colores.primary, size: 20),
                                      ),
                                      const SizedBox(height: 4),
                                      IconButton(
                                        tooltip: 'Eliminar destino',
                                        onPressed: () => _confirmarEliminacion(destino),
                                        style: IconButton.styleFrom(backgroundColor: colores.errorContainer.withValues(alpha: 0.35)),
                                        icon: Icon(Icons.delete_outline_rounded, color: colores.error, size: 20),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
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

  Future<Destino?> _mostrarFormulario(BuildContext context, {Destino? destino}) => showDialog<Destino>(
        context: context,
        builder: (_) => _FormularioDestinoDialog(destino: destino),
      );
}

class _FormularioDestinoDialog extends StatefulWidget {
  const _FormularioDestinoDialog({this.destino});

  final Destino? destino;

  @override
  State<_FormularioDestinoDialog> createState() => _FormularioDestinoDialogState();
}

class _FormularioDestinoDialogState extends State<_FormularioDestinoDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombre;
  late final TextEditingController _municipio;
  late final TextEditingController _ubicacion;
  late final TextEditingController _categoria;
  late final TextEditingController _descripcion;
  late final TextEditingController _historia;
  late final TextEditingController _actividades;
  late final TextEditingController _recomendaciones;
  late final TextEditingController _imagen;

  @override
  void initState() {
    super.initState();
    final destino = widget.destino;
    _nombre = TextEditingController(text: destino?.nombre ?? '');
    _municipio = TextEditingController(text: destino?.municipio ?? '');
    _ubicacion = TextEditingController(text: destino?.ubicacion ?? 'Oaxaca');
    _categoria = TextEditingController(text: destino?.categoria ?? '');
    _descripcion = TextEditingController(text: destino?.descripcion ?? '');
    _historia = TextEditingController(text: destino?.historia ?? '');
    _actividades = TextEditingController(text: destino?.actividades.join('\n') ?? '');
    _recomendaciones = TextEditingController(text: destino?.recomendaciones.join('\n') ?? '');
    _imagen = TextEditingController(text: destino?.imagen ?? 'assets/images/hierve_el_agua.jpg');
  }

  @override
  void dispose() {
    for (final c in [_nombre, _municipio, _ubicacion, _categoria, _descripcion, _historia, _actividades, _recomendaciones, _imagen]) {
      c.dispose();
    }
    super.dispose();
  }

  List<String> _lineas(String valor) => valor
      .split('\n')
      .map((linea) => linea.trim())
      .where((linea) => linea.isNotEmpty)
      .toList(growable: false);

  String _crearId(String nombre) {
    final base = nombre.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-|-$'), '');
    return '$base-${DateTime.now().microsecondsSinceEpoch}';
  }

  @override
  Widget build(BuildContext context) {
    final destino = widget.destino;
    final colores = Theme.of(context).colorScheme;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      destino == null ? 'Nuevo destino' : 'Editar destino',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded)),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Completa la información del destino turístico.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colores.onSurfaceVariant),
              ),
              const SizedBox(height: 20),
              Flexible(
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _CampoFormulario(controller: _nombre, label: 'Nombre', icon: Icons.place_outlined),
                        _CampoFormulario(controller: _municipio, label: 'Municipio', icon: Icons.location_city_outlined),
                        _CampoFormulario(controller: _ubicacion, label: 'Ubicación', icon: Icons.map_outlined),
                        _CampoFormulario(controller: _categoria, label: 'Categoría', icon: Icons.category_outlined),
                        _CampoFormulario(controller: _descripcion, label: 'Descripción', icon: Icons.notes_rounded, maxLines: 3),
                        _CampoFormulario(controller: _historia, label: 'Historia', icon: Icons.history_edu_outlined, maxLines: 3, requerido: false),
                        _CampoFormulario(controller: _actividades, label: 'Actividades (una por línea)', icon: Icons.local_activity_outlined, maxLines: 3, requerido: false),
                        _CampoFormulario(controller: _recomendaciones, label: 'Recomendaciones (una por línea)', icon: Icons.tips_and_updates_outlined, maxLines: 3, requerido: false),
                        _CampoFormulario(controller: _imagen, label: 'Ruta o URL de imagen', icon: Icons.image_outlined, requerido: false),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancelar'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        if (!_formKey.currentState!.validate()) return;
                        Navigator.pop(
                          context,
                          Destino(
                            id: destino?.id ?? _crearId(_nombre.text),
                            nombre: _nombre.text.trim(),
                            municipio: _municipio.text.trim(),
                            ubicacion: _ubicacion.text.trim(),
                            categoria: _categoria.text.trim(),
                            descripcion: _descripcion.text.trim(),
                            historia: _historia.text.trim(),
                            actividades: _lineas(_actividades.text),
                            recomendaciones: _lineas(_recomendaciones.text),
                            imagen: _imagen.text.trim().isEmpty ? 'assets/images/hierve_el_agua.jpg' : _imagen.text.trim(),
                          ),
                        );
                      },
                      child: const Text('Guardar destino'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CampoFormulario extends StatelessWidget {
  const _CampoFormulario({
    required this.controller,
    required this.label,
    required this.icon,
    this.maxLines = 1,
    this.requerido = true,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final int maxLines;
  final bool requerido;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: TextFormField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: maxLines > 1 ? Padding(padding: const EdgeInsets.only(bottom: 44), child: Icon(icon)) : Icon(icon),
            alignLabelWithHint: maxLines > 1,
          ),
          validator: requerido
              ? (valor) => valor == null || valor.trim().isEmpty ? 'Completa este campo.' : null
              : null,
        ),
      );
}
