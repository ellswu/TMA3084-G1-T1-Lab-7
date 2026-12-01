import 'package:flutter/material.dart';

/// Firestore stores the key (a String); the app maps it to an icon.
const Map<String, IconData> serviceIcons = {
  'repair': Icons.build,
  'cleaning': Icons.cleaning_services,
  'delivery': Icons.local_shipping,
  'tech': Icons.computer,
  'food': Icons.restaurant,
  'health': Icons.health_and_safety,
  'education': Icons.school,
  'transport': Icons.directions_car,
  'design': Icons.brush,
  'other': Icons.hexagon,
};

IconData iconFor(String key) => serviceIcons[key] ?? Icons.hexagon;
