import 'package:flutter/material.dart';

enum AccentColor {
  purple('Purple', Color(0xFF7C4DFF)),
  blue('Blue', Color(0xFF2979FF)),
  teal('Teal', Color(0xFF00BFA5)),
  green('Green', Color(0xFF43A047)),
  orange('Orange', Color(0xFFFF9100)),
  pink('Pink', Color(0xFFE91E63));

  const AccentColor(this.label, this.seedColor);

  final String label;
  final Color seedColor;
}
