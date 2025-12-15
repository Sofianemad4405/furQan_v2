import 'package:flutter/material.dart';

class ModeConfig {
  final String id;
  final String label;
  final String arabic;
  final Color baseColor;
  final Color accentColor;
  final IconData icon;

  const ModeConfig({
    required this.id,
    required this.label,
    required this.arabic,
    required this.baseColor,
    required this.accentColor,
    required this.icon,
  });
}
