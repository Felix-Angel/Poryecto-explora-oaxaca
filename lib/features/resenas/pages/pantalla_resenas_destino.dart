import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/destino.dart';
import '../../../shared/widgets/widget_encabezado_seccion.dart';
import '../../catalogo/widgets/estado_carga.dart';
import '../models/resena.dart';
import '../resenas_repository.dart';

class PantallaResenasDestino extends StatefulWidget {
  const PantallaResenasDestino({
    super.key,
    required this.destino,
    this.repository = const ResenasRepository(),
  });

  final Destino destino;
  final ResenasRepository repository;

  @override
  State<PantallaResenasDestino> createState() => _PantallaResenasDestinoState();
}

class _PantallaResenasDestinoState extends State<PantallaResenasDestino> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _comentario = TextEditingController();
  late Future<List<Resena>> _resenas;
  int _calificacion = 5;
  bool _enviando = false;

  @override
  void initState() {
    super.initState();
    _resenas = widget.repository.cargarResenas(widget.destino.id);
  }

  @override
  void dispose() {
    _nombre.dispose();
    _comentario.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _enviando = true);
    try {
      await widget.repository.crearResena(
        destinoId: widget.destino.id,
        nombre: _nombre.text.trim(),
        comentario: _comentario.text.trim(),
        calificacion: _calificacion,
      );
      _nombre.clear();
      _comentario.clear();
      if (!mounted) return;
      setState(() {
        _calificacion = 5;
        _resenas = widget.repository.cargarResenas(widget.destino.id);
      });
      FocusScope.of(context).unfocus();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Reseña guardada.')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo guardar la reseña: $error')),
      );
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  void _reintentarCarga() {
    setState(() {
      _resenas = widget.repository.cargarResenas(widget.destino.id);
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Reseñas')),
    body: SafeArea(
      child: FutureBuilder<List<Resena>>(
        future: _resenas,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const EstadoCarga(mensaje: 'Cargando reseñas...');
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off_outlined, size: 44),
                    const SizedBox(height: 12),
                    Text(
                      'No se pudieron cargar las reseñas. ${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _reintentarCarga,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            );
          }

          final resenas = snapshot.data ?? const <Resena>[];
          final promedio = resenas.isEmpty
              ? 0.0
              : resenas.fold<int>(0, (suma, item) => suma + item.calificacion) /
                    resenas.length;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            children: [
              WidgetEncabezadoSeccion(
                titulo: widget.destino.nombre,
                subtitulo: 'Opiniones de visitantes',
                icono: Icons.rate_review_outlined,
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: AppTheme.maiz,
                        size: 30,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        resenas.isEmpty
                            ? 'Sin calificaciones'
                            : promedio.toStringAsFixed(1),
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      Text(
                        '${resenas.length} ${resenas.length == 1 ? 'reseña' : 'reseñas'}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Comparte tu experiencia',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Form(
                key: _formKey,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextFormField(
                          controller: _nombre,
                          decoration: const InputDecoration(
                            labelText: 'Tu nombre',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          validator: (valor) =>
                              valor == null || valor.trim().isEmpty
                              ? 'Escribe tu nombre.'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _comentario,
                          minLines: 2,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            labelText: '¿Cómo fue tu visita?',
                            alignLabelWithHint: true,
                          ),
                          validator: (valor) =>
                              valor == null || valor.trim().isEmpty
                              ? 'Escribe un comentario.'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            const Text('Calificación'),
                            const SizedBox(width: 8),
                            ...List.generate(
                              5,
                              (index) => IconButton(
                                visualDensity: VisualDensity.compact,
                                tooltip: '${index + 1} estrellas',
                                onPressed: _enviando
                                    ? null
                                    : () => setState(
                                        () => _calificacion = index + 1,
                                      ),
                                icon: Icon(
                                  index < _calificacion
                                      ? Icons.star_rounded
                                      : Icons.star_outline_rounded,
                                  color: AppTheme.maiz,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _enviando ? null : _enviar,
                            icon: _enviando
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.send_outlined),
                            label: Text(
                              _enviando ? 'Enviando...' : 'Publicar reseña',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Opiniones',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              if (resenas.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(18),
                    child: Text(
                      'Todavía no hay reseñas. Puedes escribir la primera.',
                    ),
                  ),
                )
              else
                ...resenas.map((resena) => _TarjetaResena(resena: resena)),
            ],
          );
        },
      ),
    ),
  );
}

class _TarjetaResena extends StatelessWidget {
  const _TarjetaResena({required this.resena});

  final Resena resena;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Text(resena.nombre.characters.first.toUpperCase()),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  resena.nombre,
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                _fecha(resena.fecha),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: List.generate(
              5,
              (index) => Icon(
                index < resena.calificacion
                    ? Icons.star_rounded
                    : Icons.star_outline_rounded,
                color: AppTheme.maiz,
                size: 19,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(resena.comentario),
        ],
      ),
    ),
  );

  String _fecha(DateTime fecha) =>
      '${fecha.day.toString().padLeft(2, '0')}/${fecha.month.toString().padLeft(2, '0')}/${fecha.year}';
}
