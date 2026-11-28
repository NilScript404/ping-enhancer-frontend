import 'package:flutter/material.dart';

class GameItem {
  GameItem({
    required this.name,
    required this.processName,
  });

  final String name;
  final String processName;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.length >= 2
        ? name.substring(0, 2).toUpperCase()
        : name.toUpperCase();
  }

  Color get badgeColor {
    const palette = [
      Colors.orange,
      Colors.pink,
      Colors.blue,
      Colors.purple,
      Colors.lightBlue,
      Colors.amber,
      Colors.teal,
    ];
    return palette[name.hashCode.abs() % palette.length];
  }

  factory GameItem.fromJson(Map<String, dynamic> json) {
    return GameItem(
      name: json['name']?.toString() ?? '',
      processName: json['process_name']?.toString() ?? '',
    );
  }
}
