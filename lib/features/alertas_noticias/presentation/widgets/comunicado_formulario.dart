import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../domain/entities/adjunto_comunicado.dart';
import '../../domain/entities/tipo_comunicado.dart';

class DatosNuevoComunicado {
  const DatosNuevoComunicado({
    required this.tipo,
    required this.titulo,
    required this.mensaje,
    required this.categoria,
    required this.destinatarios,
    this.adjunto,
  });

  final TipoComunicado tipo;
  final String titulo;
  final String mensaje;
  final CategoriaComunicado categoria;
  final DestinatariosComunicado destinatarios;
  final AdjuntoComunicado? adjunto;
}

class ComunicadoFormulario extends StatefulWidget {
  const ComunicadoFormulario({
    super.key,
    required this.creando,
    required this.onPublicar,
  });

  final bool creando;
  final ValueChanged<DatosNuevoComunicado> onPublicar;

  @override
  State<ComunicadoFormulario> createState() => ComunicadoFormularioState();
}

class ComunicadoFormularioState extends State<ComunicadoFormulario> {
  static const int _maximoBytes = 15 * 1024 * 1024;

  final _formKey = GlobalKey<FormState>();
  final _titulo = TextEditingController();
  final _mensaje = TextEditingController();

  TipoComunicado _tipo = TipoComunicado.noticia;
  CategoriaComunicado _categoria = CategoriaComunicado.comunidad;
  DestinatariosComunicado _destinatarios =
      DestinatariosComunicado.todaLaComunidad;
  AdjuntoComunicado? _adjunto;
  String? _errorAdjunto;

  @override
  void dispose() {
    _titulo.dispose();
    _mensaje.dispose();
    super.dispose();
  }

  void limpiar() {
    _titulo.clear();
    _mensaje.clear();
    setState(() {
      _tipo = TipoComunicado.noticia;
      _categoria = CategoriaComunicado.comunidad;
      _destinatarios = DestinatariosComunicado.todaLaComunidad;
      _adjunto = null;
      _errorAdjunto = null;
    });
    _formKey.currentState?.reset();
  }

  Future<void> _seleccionarAdjunto() async {
    final archivo = await FilePicker.pickFile(
      dialogTitle: 'Selecciona un adjunto',
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
    );

    if (archivo == null) return;

    final tamano = await archivo.length();
    if (tamano != null && tamano > _maximoBytes) {
      if (!mounted) return;
      setState(() => _errorAdjunto = 'El archivo supera el límite de 15 MB.');
      return;
    }

    final bytes = await archivo.readAsBytes();
    if (!mounted) return;

    setState(() {
      _adjunto = AdjuntoComunicado(nombre: archivo.name, bytes: bytes);
      _errorAdjunto = null;
    });
  }

  void _publicar() {
    if (!_formKey.currentState!.validate()) return;
    if (_errorAdjunto != null) return;

    widget.onPublicar(
      DatosNuevoComunicado(
        tipo: _tipo,
        titulo: _titulo.text.trim(),
        mensaje: _mensaje.text.trim(),
        categoria: _categoria,
        destinatarios: _destinatarios,
        adjunto: _adjunto,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);
    final esAlerta = _tipo.esAlerta;

    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  esAlerta
                      ? Icons.warning_amber_rounded
                      : Icons.campaign_outlined,
                  color: esAlerta ? p.danger : p.primary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'Nueva publicación',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Publica una noticia informativa o una alerta urgente para la comunidad.',
              style: theme.textTheme.bodySmall?.copyWith(color: p.inkMuted),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: _SelectorTipo(
                    etiqueta: 'Noticia / Comunicado',
                    icono: Icons.article_outlined,
                    seleccionado: !esAlerta,
                    color: p.primary,
                    onTap: () => setState(
                      () => _tipo = TipoComunicado.noticia,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _SelectorTipo(
                    etiqueta: 'Alerta Urgente',
                    icono: Icons.warning_amber_rounded,
                    seleccionado: esAlerta,
                    color: p.danger,
                    onTap: () => setState(
                      () => _tipo = TipoComunicado.alerta,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _titulo,
              maxLength: 150,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Título',
                hintText: 'Ej: Corte de suministro de agua...',
                prefixIcon: Icon(Icons.title_outlined),
              ),
              validator: (valor) => (valor?.trim().isEmpty ?? true)
                  ? 'Ingresa un título.'
                  : null,
            ),
            const SizedBox(height: AppSpacing.md),
            LayoutBuilder(
              builder: (context, constraints) {
                final apilado = constraints.maxWidth < 620;
                final destinatarios = DropdownButtonFormField<
                  DestinatariosComunicado
                >(
                  initialValue: _destinatarios,
                  decoration: const InputDecoration(
                    labelText: 'Destinatarios',
                    prefixIcon: Icon(Icons.people_outline),
                  ),
                  items: [
                    for (final destinatario
                        in DestinatariosComunicado.values)
                      DropdownMenuItem(
                        value: destinatario,
                        child: Text(destinatario.etiqueta),
                      ),
                  ],
                  onChanged: (valor) {
                    if (valor != null) {
                      setState(() => _destinatarios = valor);
                    }
                  },
                );
                final categoria = DropdownButtonFormField<CategoriaComunicado>(
                  initialValue: _categoria,
                  decoration: const InputDecoration(
                    labelText: 'Categoría',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: [
                    for (final categoria in CategoriaComunicado.values)
                      DropdownMenuItem(
                        value: categoria,
                        child: Text(categoria.etiqueta),
                      ),
                  ],
                  onChanged: (valor) {
                    if (valor != null) {
                      setState(() => _categoria = valor);
                    }
                  },
                );

                if (apilado) {
                  return Column(
                    children: [
                      destinatarios,
                      const SizedBox(height: AppSpacing.md),
                      categoria,
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(child: destinatarios),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(child: categoria),
                  ],
                );
              },
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _mensaje,
              minLines: 4,
              maxLines: 7,
              maxLength: 5000,
              decoration: const InputDecoration(
                labelText: 'Mensaje',
                hintText: 'Escribe el detalle del aviso...',
                alignLabelWithHint: true,
              ),
              validator: (valor) => (valor?.trim().isEmpty ?? true)
                  ? 'Ingresa el mensaje.'
                  : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            if (_adjunto == null)
              OutlinedButton.icon(
                onPressed: widget.creando ? null : _seleccionarAdjunto,
                icon: const Icon(Icons.attach_file_rounded),
                label: const Text('Adjuntar PDF o imagen (opcional)'),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: p.surfaceAlt,
                  borderRadius: AppRadii.smAll,
                  border: Border.all(color: p.border),
                ),
                child: Row(
                  children: [
                    Icon(Icons.attach_file_rounded, size: 18, color: p.primary),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        _adjunto!.nombre,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Quitar adjunto',
                      onPressed: widget.creando
                          ? null
                          : () => setState(() => _adjunto = null),
                      icon: const Icon(Icons.close_rounded, size: 18),
                    ),
                  ],
                ),
              ),
            if (_errorAdjunto != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                _errorAdjunto!,
                style: theme.textTheme.bodySmall?.copyWith(color: p.danger),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: widget.creando ? null : _publicar,
                icon: widget.creando
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send_rounded),
                label: Text(
                  widget.creando ? 'Publicando...' : 'Publicar y notificar',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectorTipo extends StatelessWidget {
  const _SelectorTipo({
    required this.etiqueta,
    required this.icono,
    required this.seleccionado,
    required this.color,
    required this.onTap,
  });

  final String etiqueta;
  final IconData icono;
  final bool seleccionado;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.mdAll,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: seleccionado
                ? color.withValues(alpha: 0.12)
                : p.surfaceAlt,
            borderRadius: AppRadii.mdAll,
            border: Border.all(
              color: seleccionado
                  ? color.withValues(alpha: 0.7)
                  : p.border,
              width: seleccionado ? 1.4 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icono,
                size: 20,
                color: seleccionado ? color : p.inkMuted,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  etiqueta,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: seleccionado ? color : p.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (seleccionado)
                Icon(Icons.check_circle_rounded, size: 18, color: color),
            ],
          ),
        ),
      ),
    );
  }
}
