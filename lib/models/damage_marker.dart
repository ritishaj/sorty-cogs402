import 'package:flutter/material.dart';

class DamageMarker {
  DamageMarker({
    required this.id,
    required this.position,
    required this.radius,
    required this.damageType,
    required this.imageIndex,
    this.severityLevel,
  });
  
  final int id;
  final Offset position;
  final double radius;
  final String damageType;
  final int imageIndex; // 0 = front, 1 = back, 2 = tag
  final int? severityLevel; // 1 = Severe, 2 = Significant, 3 = Moderate, 4 = Minor (or for Pilling: 1 = Heavy, 2 = Moderate, 3 = Light)
  
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'position': {
        'dx': position.dx,
        'dy': position.dy,
      },
      'radius': radius,
      'damageType': damageType,
      'imageIndex': imageIndex,
      'severityLevel': severityLevel,
    };
  }
  
  factory DamageMarker.fromMap(Map<String, dynamic> map) {
    return DamageMarker(
      id: map['id'] as int,
      position: Offset(
        map['position']['dx'] as double,
        map['position']['dy'] as double,
      ),
      radius: map['radius'] as double,
      damageType: map['damageType'] as String,
      imageIndex: map['imageIndex'] as int,
      severityLevel: map['severityLevel'] as int?,
    );
  }
} 