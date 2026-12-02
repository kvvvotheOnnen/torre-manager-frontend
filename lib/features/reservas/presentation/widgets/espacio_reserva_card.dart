import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../domain/entities/espacio_reservable.dart';

class EspacioReservaCard extends StatelessWidget {
  const EspacioReservaCard({
    super.key,
    required this.espacio,
    required this.onTap,
  });

  final EspacioReservable espacio;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.xlAll,
        child: Ink(
          height: 190,
          decoration: BoxDecoration(
            borderRadius: AppRadii.xlAll,
            border: Border.all(color: p.border),
            boxShadow: AppShadows.soft(p.isDark),
          ),
          child: ClipRRect(
            borderRadius: AppRadii.xlAll,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _ImagenEspacio(imagen: espacio.imagen),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Color(0xB3000000)],
                      stops: [0.45, 1],
                    ),
                  ),
                ),
                Positioned(
                  left: AppSpacing.lg,
                  right: AppSpacing.lg,
                  bottom: AppSpacing.lg,
                  child: Text(
                    espacio.nombre,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      shadows: const [
                        Shadow(color: Colors.black54, blurRadius: 8),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: AppSpacing.md,
                  right: AppSpacing.md,
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.35),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ImagenEspacio extends StatelessWidget {
  const _ImagenEspacio({required this.imagen});

  final String? imagen;

  @override
  Widget build(BuildContext context) {
    final ruta = imagen;
    if (ruta == null || ruta.isEmpty) {
      return const _MarcadorImagen();
    }

    final url = ruta.startsWith('http')
        ? ruta
        : '${AppConfig.apiBaseUrl}/${ruta.replaceFirst(RegExp(r'^/+'), '')}';

    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => const _MarcadorImagen(),
    );
  }
}

class _MarcadorImagen extends StatelessWidget {
  const _MarcadorImagen();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A2233), Color(0xFF0B1220), Color(0xFF233252)],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          size: 44,
          color: Colors.white.withValues(alpha: 0.32),
        ),
      ),
    );
  }
}
