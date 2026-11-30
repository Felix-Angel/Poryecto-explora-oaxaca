import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/destino.dart';
import '../../../shared/widgets/widget_encabezado_seccion.dart';
import '../../catalogo/widgets/estado_carga.dart';
import '../../catalogo/widgets/estado_vacio.dart';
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reseña publicada correctamente.')),
      );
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
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Scaffold(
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
                      EstadoVacio(
                        titulo: 'No se pudieron cargar las reseñas',
                        mensaje: '${snapshot.error}',
                        icono: Icons.cloud_off_outlined,
                      ),
                      OutlinedButton.icon(
                        onPressed: _reintentarCarga,
                        icon: const Icon(Icons.refresh_rounded),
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
                : resenas.fold<int>(0, (suma, item) => suma + item.calificacion) / resenas.length;

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                WidgetEncabezadoSeccion(
                  titulo: widget.destino.nombre,
                  subtitulo: 'Opiniones y experiencias de visitantes.',
                  icono: Icons.rate_review_outlined,
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Wrap(
                      spacing: 16,
                      runSpacing: 12,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: AppTheme.maiz.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(Icons.star_rounded, color: AppTheme.maiz, size: 30),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    resenas.isEmpty ? 'Sin calificaciones' : promedio.toStringAsFixed(1),
                                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                  Text(
                                    resenas.isEmpty ? 'Aún no hay opiniones' : 'Calificación promedio',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colores.onSurfaceVariant),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: colores.primaryContainer.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Text(
                            '${resenas.length} ${resenas.length == 1 ? 'reseña' : 'reseñas'}',
                            style: TextStyle(color: colores.primary, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  'Comparte tu experiencia',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                Form(
                  key: _formKey,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextFormField(
                            controller: _nombre,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Tu nombre',
                              prefixIcon: Icon(Icons.person_outline_rounded),
                            ),
                            validator: (valor) =>
                                valor == null || valor.trim().isEmpty ? 'Escribe tu nombre.' : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _comentario,
                            minLines: 3,
                            maxLines: 5,
                            decoration: const InputDecoration(
                              labelText: '¿Cómo fue tu visita?',
                              alignLabelWithHint: true,
                              prefixIcon: Padding(
                                padding: EdgeInsets.only(bottom: 48),
                                child: Icon(Icons.chat_bubble_outline_rounded),
                              ),
                            ),
                            validator: (valor) =>
                                valor == null || valor.trim().isEmpty ? 'Escribe un comentario.' : null,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Calificación',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 4,
                            children: List.generate(
                              5,
                              (index) => IconButton(
                                visualDensity: VisualDensity.compact,
                                tooltip: '${index + 1} estrellas',
                                onPressed: _enviando ? null : () => setState(() => _calificacion = index + 1),
                                icon: Icon(
                                  index < _calificacion ? Icons.star_rounded : Icons.star_outline_rounded,
                                  color: AppTheme.maiz,
                                  size: 30,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: _enviando ? null : _enviar,
                              icon: _enviando
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                    )
                                  : const Icon(Icons.send_rounded),
                              label: Text(_enviando ? 'Publicando...' : 'Publicar reseña'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  'Opiniones recientes',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                if (resenas.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Icon(Icons.reviews_outlined, size: 40, color: colores.onSurfaceVariant),
                          const SizedBox(height: 12),
                          Text(
                            'Todavía no hay reseñas',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Sé la primera persona en compartir su experiencia.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colores.onSurfaceVariant),
                          ),
                        ],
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
}

class _TarjetaResena extends StatelessWidget {
  const _TarjetaResena({required this.resena});

  final Resena resena;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final inicial = resena.nombre.trim().isEmpty ? '?' : resena.nombre.trim().characters.first.toUpperCase();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: colores.primaryContainer.withValues(alpha: 0.7),
                    foregroundColor: colores.primary,
                    child: Text(inicial, style: const TextStyle(fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          resena.nombre,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _fecha(resena.fecha),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colores.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: List.generate(
                  5,
                  (index) => Icon(
                    index < resena.calificacion ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: AppTheme.maiz,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                resena.comentario,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      height: 1.55,
                      color: colores.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _fecha(DateTime fecha) =>
      '${fecha.day.toString().padLeft(2, '0')}/${fecha.month.toString().padLeft(2, '0')}/${fecha.year}';
}
