import 'package:flutter/material.dart';

class PrayerListItem {
  final String key;
  final String name;
  final String time;
  final String description;
  final IconData icon;
  final bool isCustomized;

  PrayerListItem(
    this.key,
    this.name,
    this.time,
    this.description,
    this.icon, {
    this.isCustomized = false,
  });
}
