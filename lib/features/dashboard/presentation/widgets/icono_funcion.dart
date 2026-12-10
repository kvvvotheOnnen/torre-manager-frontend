import 'package:flutter/material.dart';

/// Traduce el nombre de ícono que envía el backend en el catálogo de funciones.
IconData iconoDeFuncion(String nombre) {
  return switch (nombre) {
    'add_home' => Icons.add_home_outlined,
    'badge' => Icons.badge_outlined,
    'campaign' => Icons.campaign_outlined,
    'cleaning' => Icons.cleaning_services_outlined,
    'domain' => Icons.domain_outlined,
    'event' => Icons.event_available_outlined,
    'handyman' => Icons.handyman_outlined,
    'history' => Icons.history_rounded,
    'payments' => Icons.payments_outlined,
    'package' => Icons.inventory_2_outlined,
    'storefront' => Icons.storefront_outlined,
    'how_to_vote' => Icons.how_to_vote_outlined,
    'info' => Icons.info_outline,
    'star' => Icons.auto_awesome_outlined,
    'security' => Icons.security_outlined,
    _ => Icons.widgets_outlined,
  };
}
