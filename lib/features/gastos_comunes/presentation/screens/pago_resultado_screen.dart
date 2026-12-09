import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/formato_moneda.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../../auth/domain/entities/usuario.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';

class PagoResultadoScreen extends StatelessWidget {
  const PagoResultadoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final params = GoRouterState.of(context).uri.queryParameters;
    final estado = params['estado'] ?? 'error';
    final monto = int.tryParse(params['monto'] ?? '') ?? 0;
    final pagoId = params['pago_id'];
    final esReserva = params['origen'] == 'reserva';
    final auth = context.watch<AuthBloc>().state;
    final usuario = auth is AuthSuccess ? auth.usuario : null;
    final aprobado = estado == 'aprobado';
    final rechazado = estado == 'rechazado';
    final cancelado = estado == 'cancelado';

    final p = context.palette;
    final color = aprobado
        ? p.success
        : rechazado
        ? p.danger
        : p.accent;
    final titulo = aprobado
        ? 'Pago realizado'
        : rechazado
        ? 'Pago rechazado'
        : cancelado
        ? 'Pago cancelado'
        : 'No pudimos confirmar el pago';
    final mensaje = aprobado
        ? esReserva
              ? 'El pago fue confirmado correctamente. Tu reserva quedó concretada.'
              : 'El pago fue confirmado correctamente. Tu boleta ya aparece como pagada.'
        : rechazado
        ? esReserva
              ? 'El pago no fue autorizado. Puedes reintentar mientras el plazo de la reserva siga vigente.'
              : 'El pago no fue autorizado. No se generó ningún cobro ni consecuencia adicional.'
        : cancelado
        ? 'El pago fue cancelado antes de finalizar.'
        : 'No se pudo obtener el resultado del pago. Revisa el estado de tu reserva.';

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: GlassCard(
                  glowColor: color,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.14),
                          borderRadius: AppRadii.lgAll,
                          border: Border.all(
                            color: color.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Icon(
                          aprobado
                              ? Icons.check_circle_rounded
                              : rechazado
                              ? Icons.cancel_rounded
                              : Icons.info_rounded,
                          color: color,
                          size: 40,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      StatusPill(
                        label: estado.toUpperCase(),
                        color: color,
                        compact: true,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        titulo,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        mensaje,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: p.inkMuted),
                      ),
                      if (monto > 0) ...[
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          formatearPrecio(monto),
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                      if (pagoId != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Referencia de pago: $pagoId',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: p.inkMuted),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.xl),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => _volver(context, usuario, esReserva),
                          icon: const Icon(Icons.arrow_forward_rounded),
                          label: Text(
                            usuario == null
                                ? 'Iniciar sesión'
                                : esReserva
                                ? 'Ir a mis reservas'
                                : 'Ir a gastos comunes',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _volver(BuildContext context, Usuario? usuario, bool esReserva) {
    if (usuario == null) {
      context.go(AppRoutes.login);
      return;
    }

    if (esReserva) {
      context.go(AppRoutes.reservas);
      return;
    }

    if (usuario.rol == Rol.residente || usuario.rol == Rol.propietario) {
      context.go(AppRoutes.residenteGastos);
      return;
    }

    context.go(AppRoutes.dashboard);
  }
}
