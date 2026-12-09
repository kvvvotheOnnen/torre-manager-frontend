import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/services/exportador_operaciones_pdf_service.dart';
import '../../../../core/widgets/app_content.dart';
import '../../../../core/widgets/app_scroll_view.dart';
import '../../../../core/widgets/buscador_unidad.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/selector_foto.dart';
import '../../../auth/domain/entities/usuario.dart';
import '../../../dashboard/presentation/bloc/funciones_dashboard_bloc.dart';
import '../../../dashboard/presentation/widgets/shell_funciones.dart';
import '../bloc/paqueteria_bloc.dart';
import '../../domain/entities/paquete.dart';
import '../../domain/entities/paquete_foto.dart';
import '../../domain/entities/unidad_gestionable.dart';
import '../widgets/operacion_paquete_tile.dart';
import '../widgets/paquete_card_image.dart';
import '../widgets/paquete_detalle_dialog.dart';
import '../widgets/selector_estado_paquete.dart';

class PaqueteriaGestionScreen extends StatefulWidget {
  const PaqueteriaGestionScreen({super.key, required this.usuario});

  final Usuario usuario;

  @override
  State<PaqueteriaGestionScreen> createState() =>
      _PaqueteriaGestionScreenState();
}

class _PaqueteriaGestionScreenState extends State<PaqueteriaGestionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descripcionController = TextEditingController();
  final _remitenteController = TextEditingController();
  final _busquedaController = TextEditingController();
  PaqueteFoto? _foto;
  String _busqueda = '';
  UnidadGestionable? _unidadSeleccionada;
  EstadoPaqueteVista _vista = EstadoPaqueteVista.pendientes;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<PaqueteriaBloc>().add(const PaqueteriaSolicitada());
      context.read<PaqueteriaBloc>().add(const PaqueteriaUnidadesSolicitadas());
      context.read<FuncionesDashboardBloc>().add(const FuncionesSolicitadas());
    });
  }

  @override
  void dispose() {
    _descripcionController.dispose();
    _remitenteController.dispose();
    _busquedaController.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFoto(StateSetter setDialogState) async {
    final picker = ImagePicker();
    final imagen = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (imagen != null) {
      final bytes = await imagen.readAsBytes();
      if (!mounted) return;
      setDialogState(
        () => _foto = PaqueteFoto(bytes: bytes, nombre: imagen.name),
      );
    }
  }

  Future<void> _solicitarRetiro(BuildContext context, Paquete paquete) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final nombre = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _DialogoRetiro(),
    );

    if (nombre == null || !context.mounted) return;
    context.read<PaqueteriaBloc>().add(PaqueteRetirado(paquete.id, nombre));
  }

  void _registrar() {
    if (!_formKey.currentState!.validate()) return;
    final unidad = _unidadSeleccionada!;
    context.read<PaqueteriaBloc>().add(
      PaqueteRegistrado(
        proyectoId: unidad.proyectoId,
        descripcion: _descripcionController.text.trim(),
        remitente: _remitenteController.text.trim(),
        unidadPrincipalId: unidad.id,
        foto: _foto,
      ),
    );
    _descripcionController.clear();
    _remitenteController.clear();
    setState(() {
      _foto = null;
      _unidadSeleccionada = null;
    });
    Navigator.of(context).pop();
  }

  Future<void> _abrirFormulario() async {
    FocusManager.instance.primaryFocus?.unfocus();
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => Dialog(
        insetPadding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 540,
            maxHeight: MediaQuery.sizeOf(dialogContext).height * 0.9,
          ),
          child: SingleChildScrollView(
            child: StatefulBuilder(
              builder: (context, setDialogState) =>
                  BlocBuilder<PaqueteriaBloc, PaqueteriaState>(
                    builder: (context, state) => _FormularioRegistro(
                      formKey: _formKey,
                      descripcionController: _descripcionController,
                      remitenteController: _remitenteController,
                      unidades: state.unidades,
                      unidadSeleccionada: _unidadSeleccionada,
                      onUnidadSeleccionada: (unidad) =>
                          setState(() => _unidadSeleccionada = unidad),
                      foto: _foto,
                      onSeleccionarFoto: () => _seleccionarFoto(setDialogState),
                      onQuitarFoto: () => setDialogState(() => _foto = null),
                      onRegistrar: _registrar,
                      onCancelar: () => Navigator.of(dialogContext).pop(),
                    ),
                  ),
            ),
          ),
        ),
      ),
    );
    if (!mounted) return;
    setState(() {
      _foto = null;
      _unidadSeleccionada = null;
    });
  }

  Future<void> _mostrarEdicion(BuildContext context, Paquete paquete) async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (paquete.unidadPrincipalId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No se puede editar: el paquete no tiene unidad asociada.',
          ),
        ),
      );
      return;
    }

    final formKey = GlobalKey<FormState>();
    final descController = TextEditingController(text: paquete.descripcion);
    final remitenteController = TextEditingController(
      text: paquete.remitente ?? '',
    );
    PaqueteFoto? foto;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Editar paquete'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: descController,
                    decoration: const InputDecoration(
                      labelText: 'Descripción *',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Ingresa una descripción'
                        : null,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: remitenteController,
                    decoration: const InputDecoration(labelText: 'Remitente *'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Ingresa el remitente'
                        : null,
                  ),
                  const SizedBox(height: 8),
                  InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Unidad destinataria',
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(paquete.unidadIdentificador ?? 'Unidad'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picker = ImagePicker();
                      final imagen = await picker.pickImage(
                        source: ImageSource.gallery,
                        imageQuality: 80,
                      );
                      if (imagen != null) {
                        final bytes = await imagen.readAsBytes();
                        setState(
                          () => foto = PaqueteFoto(
                            bytes: bytes,
                            nombre: imagen.name,
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: Text(
                      foto == null
                          ? 'Cambiar foto (opcional)'
                          : 'Foto seleccionada',
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                context.read<PaqueteriaBloc>().add(
                  PaqueteActualizado(
                    id: paquete.id,
                    descripcion: descController.text.trim(),
                    remitente: remitenteController.text.trim(),
                    unidadPrincipalId: int.parse(paquete.unidadPrincipalId!),
                    foto: foto,
                  ),
                );
                Navigator.of(ctx).pop();
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
    descController.dispose();
    remitenteController.dispose();
  }

  List<Paquete> _paquetesFiltrados(List<Paquete> paquetes) {
    final q = _busqueda.trim().toLowerCase();
    if (q.isEmpty) return paquetes;
    return paquetes.where((p) {
      return p.descripcion.toLowerCase().contains(q) ||
          (p.remitente?.toLowerCase().contains(q) ?? false) ||
          (p.unidadIdentificador?.toLowerCase().contains(q) ?? false) ||
          (p.residenteNombre?.toLowerCase().contains(q) ?? false) ||
          (p.retiradoPorNombre?.toLowerCase().contains(q) ?? false) ||
          p.fechaRecepcion.toLowerCase().contains(q) ||
          (p.fechaRetiro?.toLowerCase().contains(q) ?? false) ||
          p.estado.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _exportarRetiradosPdf(List<Paquete> paquetes) async {
    if (paquetes.isEmpty) return;
    try {
      await ExportadorOperacionesPdfService.exportarPaquetesRetirados(
        paquetes: paquetes,
        filtroBusqueda: _busqueda,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('No se pudo exportar el PDF: $e')));
    }
  }

  void _abrirDetallePaquete(Paquete paquete) {
    showDialog<void>(
      context: context,
      builder: (_) => PaqueteDetalleDialog(
        paquete: paquete,
        onRetirar: paquete.estaPendiente
            ? () {
                Navigator.of(context).pop();
                _solicitarRetiro(context, paquete);
              }
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final funciones = context.watch<FuncionesDashboardBloc>().state.funciones;

    return ShellFunciones(
      usuario: widget.usuario,
      funciones: funciones,
      location: GoRouterState.of(context).matchedLocation,
      titulo: 'Paquetería del recinto',
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'registrar-paquete',
        onPressed: () {
          context.read<PaqueteriaBloc>().add(
            const PaqueteriaUnidadesSolicitadas(),
          );
          _abrirFormulario();
        },
        icon: const Icon(Icons.add),
        label: const Text('Registrar paquete'),
      ),
      body: AppContent(
        child: BlocConsumer<PaqueteriaBloc, PaqueteriaState>(
          listener: (context, state) {
            if (state.status == PaqueteriaStatus.error &&
                state.mensaje != null) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(state.mensaje!)));
            }
          },
          builder: (context, state) {
            final pendientes = state.pendientes;
            final retirados = state.retirados;
            final paquetesVista = _vista == EstadoPaqueteVista.pendientes
                ? pendientes
                : retirados;
            final paquetesFiltrados = _paquetesFiltrados(paquetesVista);
            final nombreVista = _vista == EstadoPaqueteVista.pendientes
                ? 'Pendientes'
                : 'Retirados';

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: AppFieldWidth(
                          child: TextField(
                            controller: _busquedaController,
                            decoration: InputDecoration(
                              hintText: _vista == EstadoPaqueteVista.retirados
                                  ? 'Buscar por paquete, unidad, residente, quien retiró o fecha'
                                  : 'Buscar por descripción, remitente o fecha',
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: _busqueda.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear),
                                      onPressed: () {
                                        _busquedaController.clear();
                                        setState(() => _busqueda = '');
                                      },
                                    )
                                  : null,
                            ),
                            onChanged: (v) => setState(() => _busqueda = v),
                          ),
                        ),
                      ),
                      if (_vista == EstadoPaqueteVista.retirados) ...[
                        const SizedBox(width: 12),
                        FilledButton.tonalIcon(
                          onPressed: paquetesFiltrados.isEmpty
                              ? null
                              : () => _exportarRetiradosPdf(paquetesFiltrados),
                          icon: const Icon(
                            Icons.picture_as_pdf_outlined,
                            size: 18,
                          ),
                          label: const Text('Exportar PDF'),
                        ),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: SelectorEstadoPaquete(
                    seleccionado: _vista,
                    pendientes: pendientes.length,
                    onSeleccionado: (vista) => setState(() => _vista = vista),
                  ),
                ),
                Expanded(
                  child:
                      state.status == PaqueteriaStatus.cargando &&
                          state.paquetes.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : paquetesFiltrados.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.inventory_2_outlined,
                                size: 56,
                                color: theme.colorScheme.outline,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                state.paquetes.isEmpty
                                    ? 'No hay paquetes registrados.'
                                    : _busqueda.trim().isNotEmpty
                                    ? 'Sin resultados para "$_busqueda" en $nombreVista.'
                                    : _vista == EstadoPaqueteVista.pendientes
                                    ? 'No hay paquetes pendientes.'
                                    : 'No hay paquetes retirados.',
                              ),
                            ],
                          ),
                        )
                      : _vista == EstadoPaqueteVista.retirados
                      ? SingleChildScrollView(
                          padding: appScrollPadding(
                            context,
                            padding: const EdgeInsets.all(16),
                          ),
                          child: GlassCard(
                            padding: EdgeInsets.zero,
                            child: Column(
                              children: [
                                for (
                                  var i = 0;
                                  i < paquetesFiltrados.length;
                                  i++
                                ) ...[
                                  if (i > 0) const Divider(height: 1),
                                  OperacionPaqueteTile(
                                    paquete: paquetesFiltrados[i],
                                    onAbrir: () => _abrirDetallePaquete(
                                      paquetesFiltrados[i],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        )
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            return GridView.builder(
                              padding: appScrollPadding(
                                context,
                                padding: const EdgeInsets.all(16),
                              ),
                              gridDelegate:
                                  const SliverGridDelegateWithMaxCrossAxisExtent(
                                    maxCrossAxisExtent: 330,
                                    crossAxisSpacing: 12,
                                    mainAxisSpacing: 12,
                                    mainAxisExtent: 370,
                                  ),
                              itemCount: paquetesFiltrados.length,
                              itemBuilder: (context, index) {
                                final paquete = paquetesFiltrados[index];
                                return _TarjetaPaqueteGestion(
                                  paquete: paquete,
                                  onEditar: () =>
                                      _mostrarEdicion(context, paquete),
                                  onRetirar: paquete.estaPendiente
                                      ? () => _solicitarRetiro(context, paquete)
                                      : null,
                                );
                              },
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FormularioRegistro extends StatelessWidget {
  const _FormularioRegistro({
    required this.formKey,
    required this.descripcionController,
    required this.remitenteController,
    required this.unidades,
    required this.unidadSeleccionada,
    required this.onUnidadSeleccionada,
    required this.foto,
    required this.onSeleccionarFoto,
    required this.onQuitarFoto,
    required this.onRegistrar,
    required this.onCancelar,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController descripcionController;
  final TextEditingController remitenteController;
  final List<UnidadGestionable> unidades;
  final UnidadGestionable? unidadSeleccionada;
  final ValueChanged<UnidadGestionable?> onUnidadSeleccionada;
  final PaqueteFoto? foto;
  final VoidCallback onSeleccionarFoto;
  final VoidCallback onQuitarFoto;
  final VoidCallback onRegistrar;
  final VoidCallback onCancelar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Registrar paquete',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            SelectorFoto(
              bytes: foto?.bytes,
              altura: 300,
              onSeleccionar: onSeleccionarFoto,
              onQuitar: onQuitarFoto,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: descripcionController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Título paquete (Breve descripción del paquete) *',
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Ingresa un título para el paquete'
                  : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: remitenteController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Remitente *'),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Ingresa el remitente'
                  : null,
            ),
            const SizedBox(height: 8),
            BuscadorUnidad<UnidadGestionable>(
              items: unidades,
              seleccionado: unidadSeleccionada,
              onSeleccionado: onUnidadSeleccionada,
              etiqueta: (unidad) => unidad.identificador,
              textoBusqueda: (unidad) => unidad.identificador,
              label: 'Departamento destinatario *',
              loadingMessage: 'Cargando departamentos...',
              emptyMessage: 'Sin coincidencias',
              mostrarContador: false,
              validator: (unidad) =>
                  unidad == null ? 'Selecciona un departamento' : null,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: onCancelar,
                  child: const Text('Cancelar'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: onRegistrar,
                  child: const Text('Registrar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DialogoRetiro extends StatefulWidget {
  const _DialogoRetiro();

  @override
  State<_DialogoRetiro> createState() => _DialogoRetiroState();
}

class _DialogoRetiroState extends State<_DialogoRetiro> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();

  @override
  void dispose() {
    _nombreController.dispose();
    super.dispose();
  }

  void _confirmar() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(_nombreController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Confirmar retiro'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _nombreController,
          autofocus: true,
          maxLength: 255,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Nombres y apellidos de quien retira *',
          ),
          validator: (value) => value == null || value.trim().isEmpty
              ? 'Ingresa nombres y apellidos'
              : null,
          onFieldSubmitted: (_) => _confirmar(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _confirmar,
          child: const Text('Confirmar retiro'),
        ),
      ],
    );
  }
}

class _TarjetaPaqueteGestion extends StatelessWidget {
  const _TarjetaPaqueteGestion({
    required this.paquete,
    this.onRetirar,
    this.onEditar,
  });

  final Paquete paquete;
  final VoidCallback? onRetirar;
  final VoidCallback? onEditar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pendiente = paquete.estaPendiente;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
          showDialog<void>(
            context: context,
            builder: (_) =>
                PaqueteDetalleDialog(paquete: paquete, onRetirar: onRetirar),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: PaqueteCardImage(fotoUrl: paquete.fotoUrl)),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    paquete.descripcion,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (paquete.remitente != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      'De: ${paquete.remitente}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                  if (paquete.unidadIdentificador != null) ...[
                    const SizedBox(height: 1),
                    Text(
                      'Unidad: ${paquete.unidadIdentificador}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                  const SizedBox(height: 2),
                  Text(
                    'Recibido: ${paquete.fechaRecepcion}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Chip(
                        label: Text(pendiente ? 'Pendiente' : 'Retirado'),
                        backgroundColor: pendiente
                            ? theme.colorScheme.errorContainer
                            : theme.colorScheme.tertiaryContainer,
                        labelStyle: TextStyle(
                          color: pendiente
                              ? theme.colorScheme.onErrorContainer
                              : theme.colorScheme.onTertiaryContainer,
                          fontSize: 12,
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                      if (pendiente)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Editar',
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: onEditar,
                            ),
                            FilledButton.tonalIcon(
                              style: FilledButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                              ),
                              onPressed: onRetirar,
                              icon: const Icon(Icons.check),
                              label: const Text('Retirar'),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
