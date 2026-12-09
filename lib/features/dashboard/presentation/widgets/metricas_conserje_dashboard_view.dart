import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/section_header.dart';
import '../../domain/entities/metricas_operativas_dashboard.dart';
import '../bloc/metricas_dashboard_bloc.dart';
import 'metricas_cards.dart';

class MetricasConserjeDashboardView extends StatelessWidget {
  const MetricasConserjeDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<MetricasDashboardBloc>().state;
    final metricas = state.metricas;

    if (state.cargando && metricas == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (state.tieneError && metricas == null) {
      return AppEmptyState(
        icon: Icons.cloud_off_rounded,
        title: 'No pudimos cargar las métricas',
        message: state.mensaje ?? 'Revisa tu conexión e inténtalo de nuevo.',
        actionLabel: 'Reintentar',
        onAction: () => context.read<MetricasDashboardBloc>().add(
          const MetricasDashboardRefrescadas(),
        ),
      );
    }

    if (metricas == null || !metricas.tieneDatos) {
      return AppEmptyState(
        icon: Icons.insights_outlined,
        title: 'Sin métricas disponibles',
        message:
            'Cuando existan datos operativos del proyecto aparecerán aquí.',
        actionLabel: 'Actualizar',
        onAction: () => context.read<MetricasDashboardBloc>().add(
          const MetricasDashboardRefrescadas(),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Resumen operativo',
          subtitle: 'Gráficos de operación diaria',
          trailing: IconButton(
            tooltip: 'Actualizar métricas',
            onPressed: state.cargando
                ? null
                : () => context.read<MetricasDashboardBloc>().add(
                    const MetricasDashboardRefrescadas(),
                  ),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ),
        if (state.cargando) const LinearProgressIndicator(minHeight: 2),
        const SizedBox(height: AppSpacing.sm),
        LayoutBuilder(
          builder: (context, constraints) {
            final ancho = constraints.maxWidth;

            if (ancho < 900) {
              return _LayoutApilado(metricas: metricas);
            }

            final tarjetas = _tarjetas(metricas);

            if (tarjetas.length == 1) {
              return SizedBox(height: 260, child: tarjetas.first);
            }

            return SizedBox(
              height: 260,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 2, child: tarjetas[0]),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(flex: 3, child: tarjetas[1]),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  List<Widget> _tarjetas(MetricasOperativasDashboard metricas) {
    return [
      if (metricas.unidades != null)
        MetricasUnidadesCard(metricas: metricas.unidades!),
      if (_tienePendientes(metricas))
        MetricasPendientesCard(metricas: metricas),
    ];
  }

  bool _tienePendientes(MetricasOperativasDashboard metricas) {
    return metricas.reservasPendientes != null ||
        metricas.paquetesPendientes != null ||
        metricas.publicacionesPendientes != null;
  }
}

class _LayoutApilado extends StatelessWidget {
  const _LayoutApilado({required this.metricas});

  final MetricasOperativasDashboard metricas;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (metricas.unidades != null) ...[
          SizedBox(
            height: 230,
            child: MetricasUnidadesCard(metricas: metricas.unidades!),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (_tienePendientes(metricas))
          SizedBox(
            height: 250,
            child: MetricasPendientesCard(metricas: metricas),
          ),
      ],
    );
  }

  bool _tienePendientes(MetricasOperativasDashboard metricas) {
    return metricas.reservasPendientes != null ||
        metricas.paquetesPendientes != null ||
        metricas.publicacionesPendientes != null;
  }
}
