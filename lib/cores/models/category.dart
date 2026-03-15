import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class Category extends Equatable {
  final int id;
  final String name;
  final int colorIndex;

  const Category({required this.id, required this.name, this.colorIndex = 0});

  static const List<Color> palette = [
    Color(0xFF4F8EF7), // bleu
    Color(0xFF34C984), // vert
    Color(0xFFF7A94F), // orange
    Color(0xFFE05B5B), // rouge
    Color(0xFF9B59B6), // violet
    Color(0xFF1ABC9C), // teal
    Color(0xFFE67E22), // ambre
    Color(0xFF3498DB), // bleu clair
    Color(0xFF8892A4), // gris
  ];

  Color get color => palette[colorIndex.clamp(0, palette.length - 1)];

  Map<String, dynamic> toMap() => {'name': name, 'colorIndex': colorIndex};

  factory Category.fromMap(Map<dynamic, dynamic> map) => Category(
    id: (map['id'] as num?)?.toInt() ?? 0,
    name: (map['name'] ?? '') as String,
    colorIndex: (map['colorIndex'] as num?)?.toInt() ?? 0,
  );

  @override
  List<Object> get props => [id, name, colorIndex];
}
