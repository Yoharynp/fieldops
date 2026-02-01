import 'package:flutter/material.dart';

class StatusConfig {
  final IconData icon;
  final String text;
  final Color bgColor;
  final Color textColor;
  final Color iconColor;

  const StatusConfig({
    required this.icon,
    required this.text,
    required this.bgColor,
    required this.textColor,
    required this.iconColor,
  });
}
