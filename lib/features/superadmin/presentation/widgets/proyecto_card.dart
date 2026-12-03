import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../domain/entities/resumen_proyecto.dart';

/// Tarjeta de un proyecto del portafolio del superadmin.
///
/// Muestra nombre, descripción y los conteos que ya expone el resumen de
/// proyectos. Toda la tarjeta abre el editor existente.
class ProyectoCard extends StatefulWidget {
  const ProyectoCard({super.key, required this.proyecto, required this.onTap});

  final ResumenProyecto proyecto;
  final VoidCallback onTap;

  @override
  State<ProyectoCard> createState() => _ProyectoCardState();
}

class _ProyectoCardState extends State<ProyectoCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);
    final proyecto = widget.proyecto;
    final descripcion = (proyecto.descripcion?.trim().isNotEmpty ?? false)
        ? proyecto.descripcion!.trim()
        : 'Proyecto sin descripción';

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: Semantics(
        button: true,
        label: '${proyecto.nombre}. $descripcion',
        child: AnimatedContainer(
          duration: AppDurations.base,
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, _hovered ? -4 : 0, 0),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: AppRadii.lgAll,
            border: Border.all(
              color: _hovered ? p.primary.withValues(alpha: 0.55) : p.border,
            ),
            boxShadow: _hovered
                ? AppShadows.lift(p.isDark)
                : AppShadows.soft(p.isDark),
          ),
          clipBehavior: Clip.antiAlias,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                HapticFeedback.selectionClick();
                widget.onTap();
              },
              child: Stack(
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 3,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [p.primary, p.accent]),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.md,
                      AppSpacing.lg,
                      AppSpacing.md,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [p.primary, p.primaryDeep],
                                ),
                                borderRadius: AppRadii.mdAll,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.16),
                                ),
                              ),
                              child: const Icon(
                                Icons.apartment_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    proyecto.nombre,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    descripcion,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: p.inkMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Icon(
                              Icons.edit_outlined,
                              size: 18,
                              color: p.inkMuted,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          children: [
                            _DatoProyecto(
                              icono: Icons.account_tree_rounded,
                              valor: proyecto.agrupaciones,
                              etiqueta: 'Agrup.',
                            ),
                            _DatoProyecto(
                              icono: Icons.home_work_rounded,
                              valor: proyecto.unidadesPrincipales,
                              etiqueta: 'Unidades',
                            ),
                            _DatoProyecto(
                              icono: Icons.local_parking_rounded,
                              valor: proyecto.unidadesAccesorias,
                              etiqueta: 'Accesorias',
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          children: [
                            Text(
                              'Abrir proyecto',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: p.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Spacer(),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 16,
                              color: p.primary,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DatoProyecto extends StatelessWidget {
  const _DatoProyecto({
    required this.icono,
    required this.valor,
    required this.etiqueta,
  });

  final IconData icono;
  final int valor;
  final String etiqueta;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: p.surfaceAlt,
        borderRadius: AppRadii.smAll,
        border: Border.all(color: p.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 14, color: p.inkMuted),
          const SizedBox(width: AppSpacing.xs),
          Text(
            '$valor',
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(fontWeight: FontWeight.w700, color: p.ink),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            etiqueta,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: p.inkMuted),
          ),
        ],
      ),
    );
  }
}
