import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class Coach extends Equatable {
  const Coach({
    required this.id,
    required this.name,
    required this.title,
    required this.summary,
    required this.icon,
    required this.colorHex,
    required this.systemInstructionKey,
    required this.welcomeMessage,
  });

  final String id;
  final String name;
  final String title;
  final String summary;
  final String icon;
  final int colorHex;
  final String systemInstructionKey;
  final String welcomeMessage;

  Color get accentColor => Color(colorHex);

  IconData get iconData => switch (icon) {
    'restaurant' => Icons.restaurant_menu_rounded,
    'fitness' => Icons.fitness_center_rounded,
    'pilates' => Icons.accessibility_new_rounded,
    'self_improvement' => Icons.self_improvement_rounded,
    _ => Icons.favorite_rounded,
  };

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'name': name,
      'title': title,
      'summary': summary,
      'icon': icon,
      'colorHex': colorHex,
      'systemInstructionKey': systemInstructionKey,
      'welcomeMessage': welcomeMessage,
    };
  }

  factory Coach.fromJson(Map<String, dynamic> json) {
    return Coach(
      id: json['id'] as String,
      name: json['name'] as String,
      title: json['title'] as String,
      summary: json['summary'] as String,
      icon: json['icon'] as String,
      colorHex: json['colorHex'] as int,
      systemInstructionKey: json['systemInstructionKey'] as String,
      welcomeMessage: json['welcomeMessage'] as String,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    title,
    summary,
    icon,
    colorHex,
    systemInstructionKey,
    welcomeMessage,
  ];
}
