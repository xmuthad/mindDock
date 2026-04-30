import 'package:flutter/material.dart';

class Tag {
  final int? id;
  final String name;
  final int colorValue;

  const Tag({
    this.id,
    required this.name,
    required this.colorValue,
  });

  Color get color => Color(colorValue);

  Tag copyWith({
    int? id,
    String? name,
    int? colorValue,
  }) {
    return Tag(
      id: id ?? this.id,
      name: name ?? this.name,
      colorValue: colorValue ?? this.colorValue,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'color': colorValue,
    };
  }

  factory Tag.fromMap(Map<String, dynamic> map) {
    return Tag(
      id: map['id'] as int?,
      name: map['name'] as String,
      colorValue: map['color'] as int,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Tag &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          colorValue == other.colorValue;

  @override
  int get hashCode => id.hashCode ^ name.hashCode ^ colorValue.hashCode;
}
