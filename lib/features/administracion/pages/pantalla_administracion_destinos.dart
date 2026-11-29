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
  State<PantallaAdministracionDestinos> createState() =>
      _PantallaAdministracionDestinosState();
}

class _PantallaAdministracionDestinosState
    extends State<PantallaAdministracionDestinos> {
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
      SnackBar(
        content: Text(
          destino == null ? 'Destino agregado.' : 'Destino actualizado.',
        ),
      ),
    );
  }

  Future<void> _confirmarEliminacion(Destino destino) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar destino'),
        content: Text('¿Quieres eliminar ${destino.nombre} del catálogo?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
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
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Administrar destinos')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: _crearOEditar,
      icon: const Icon(Icons.add),
      label: const Text('Agregar destino'),
    ),
    body: SafeArea(
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: WidgetEncabezadoSeccion(
              titulo: 'Gestión del catálogo',
              subtitulo: 'Agrega, edita o elimina destinos. Los cambios se mantienen mientras la app está abierta.',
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
                      ),
                    ),
                  );
                }
                return ValueListenableBuilder<List<Destino>?>(
                  valueListenable: widget.repository.destinos,
                  builder: (context, destinosCompartidos, _) {
                    final destinos = destinosCompartidos ?? snapshot.data ?? [];
                    if (destinos.isEmpty) {
                      return const Center(
                        child: Text('No hay destinos. Agrega el primero.'),
                      );
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                      itemCount: destinos.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final destino = destinos[index];
                        return Card(
                          clipBehavior: Clip.antiAlias,
                          child: Row(
                            children: [
                              WidgetImagenDestino(
                                ruta: destino.imagen,
                                ancho: 96,
                                altura: 112,
                                proporcion: null,
                                radioBorde: 0,
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    12,
                                    8,
                                    6,
                                    8,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        destino.nombre,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${destino.municipio} · ${destino.categoria}',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: 'Editar destino',
                                    onPressed: () =>
                                        _crearOEditar(destino: destino),
                                    icon: const Icon(Icons.edit_outlined),
                                  ),
                                  IconButton(
                                    tooltip: 'Eliminar destino',
                                    onPressed: () =>
                                        _confirmarEliminacion(destino),
                                    icon: const Icon(Icons.delete_outline),
                                  ),
                                ],
                              ),
                            ],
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

  Future<Destino?> _mostrarFormulario(
    BuildContext context, {
    Destino? destino,
  }) => showDialog<Destino>(
    context: context,
    builder: (_) => _FormularioDestinoDialog(destino: destino),
  );
}

class _FormularioDestinoDialog extends StatefulWidget {
  const _FormularioDestinoDialog({this.destino});

  final Destino? destino;

  @override
  State<_FormularioDestinoDialog> createState() =>
      _FormularioDestinoDialogState();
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
    _actividades = TextEditingController(
      text: destino?.actividades.join('\n') ?? '',
    );
    _recomendaciones = TextEditingController(
      text: destino?.recomendaciones.join('\n') ?? '',
    );
    _imagen = TextEditingController(
      text: destino?.imagen ?? 'assets/images/hierve_el_agua.jpg',
    );
  }

  @override
  void dispose() {
    for (final controller in [
      _nombre,
      _municipio,
      _ubicacion,
      _categoria,
      _descripcion,
      _historia,
      _actividades,
      _recomendaciones,
      _imagen,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  List<String> _lineas(String valor) => valor
      .split('\n')
      .map((linea) => linea.trim())
      .where((linea) => linea.isNotEmpty)
      .toList(growable: false);

  String _crearId(String nombre) {
    final base = nombre
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
    return '$base-${DateTime.now().microsecondsSinceEpoch}';
  }

  @override
  Widget build(BuildContext context) {
    final destino = widget.destino;
    return AlertDialog(
      title: Text(destino == null ? 'Nuevo destino' : 'Editar destino'),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _CampoFormulario(controller: _nombre, label: 'Nombre'),
                _CampoFormulario(controller: _municipio, label: 'Municipio'),
                _CampoFormulario(
                  controller: _ubicacion,
                  label: 'Ubicaci\u00f3n',
                ),
                _CampoFormulario(
                  controller: _categoria,
                  label: 'Categor\u00eda',
                ),
                _CampoFormulario(
                  controller: _descripcion,
                  label: 'Descripci\u00f3n',
                  maxLines: 3,
                ),
                _CampoFormulario(
                  controller: _historia,
                  label: 'Historia',
                  maxLines: 3,
                  requerido: false,
                ),
                _CampoFormulario(
                  controller: _actividades,
                  label: 'Actividades (una por l\u00ednea)',
                  maxLines: 3,
                  requerido: false,
                ),
                _CampoFormulario(
                  controller: _recomendaciones,
                  label: 'Recomendaciones (una por l\u00ednea)',
                  maxLines: 3,
                  requerido: false,
                ),
                _CampoFormulario(
                  controller: _imagen,
                  label: 'Ruta o URL de imagen',
                  requerido: false,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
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
                imagen: _imagen.text.trim().isEmpty
                    ? 'assets/images/hierve_el_agua.jpg'
                    : _imagen.text.trim(),
              ),
            );
          },
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}

class _CampoFormulario extends StatelessWidget {
  const _CampoFormulario({
    required this.controller,
    required this.label,
    this.maxLines = 1,
    this.requerido = true,
  });

  final TextEditingController controller;
  final String label;
  final int maxLines;
  final bool requerido;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(labelText: label),
      validator: requerido
          ? (valor) => valor == null || valor.trim().isEmpty
                ? 'Completa este campo.'
                : null
          : null,
    ),
  );
}
