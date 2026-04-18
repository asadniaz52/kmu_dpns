import 'package:equatable/equatable.dart';
import 'dart:ui';

/// Shape types for geometric drawing
enum ShapeType { none, line, rectangle, circle, oval, triangle, arrow, star, heart, lungs, bone }

class DrawingPoint extends Equatable {
  final Offset offset;
  final int color;
  final double size;

  const DrawingPoint({
    required this.offset,
    required this.color,
    required this.size,
  });

  Map<String, dynamic> toJson() => {
        'dx': offset.dx,
        'dy': offset.dy,
        'c': color,
        's': size,
      };

  factory DrawingPoint.fromJson(Map<String, dynamic> json) {
    return DrawingPoint(
      offset: Offset((json['dx'] as num).toDouble(), (json['dy'] as num).toDouble()),
      color: json['c'] as int,
      size: (json['s'] as num).toDouble(),
    );
  }

  @override
  List<Object?> get props => [offset, color, size];
}

class DrawingStroke extends Equatable {
  final List<DrawingPoint> points;
  final int color;
  final double size;
  final bool isEraser;
  final String? text;
  final ShapeType shapeType;

  const DrawingStroke({
    required this.points,
    required this.color,
    required this.size,
    this.isEraser = false,
    this.text,
    this.shapeType = ShapeType.none,
  });

  Map<String, dynamic> toJson() => {
        'pts': points.map((p) => p.toJson()).toList(),
        'c': color,
        's': size,
        'e': isEraser,
        if (text != null) 't': text,
        if (shapeType != ShapeType.none) 'shape': shapeType.name,
      };

  factory DrawingStroke.fromJson(Map<String, dynamic> json) {
    return DrawingStroke(
      points: (json['pts'] as List?)?.map((p) => DrawingPoint.fromJson(p)).toList() ?? [],
      color: json['c'] as int,
      size: (json['s'] as num).toDouble(),
      isEraser: json['e'] as bool? ?? false,
      text: json['t'] as String?,
      shapeType: json['shape'] != null
          ? ShapeType.values.firstWhere(
              (e) => e.name == json['shape'],
              orElse: () => ShapeType.none,
            )
          : ShapeType.none,
    );
  }

  DrawingStroke copyWith({
    List<DrawingPoint>? points,
    int? color,
    double? size,
    bool? isEraser,
    String? text,
    ShapeType? shapeType,
  }) {
    return DrawingStroke(
      points: points ?? this.points,
      color: color ?? this.color,
      size: size ?? this.size,
      isEraser: isEraser ?? this.isEraser,
      text: text ?? this.text,
      shapeType: shapeType ?? this.shapeType,
    );
  }

  @override
  List<Object?> get props => [points, color, size, isEraser, text, shapeType];
}

class DrawingEntity extends Equatable {
  final String id;
  final String notebookId;
  final String pageId;
  final List<DrawingStroke> strokes;
  final String? savedImageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  const DrawingEntity({
    required this.id,
    required this.notebookId,
    required this.pageId,
    required this.strokes,
    this.savedImageUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'notebookId': notebookId,
        'pageId': pageId,
        'strokes': strokes.map((s) => s.toJson()).toList(),
        if (savedImageUrl != null) 'savedImageUrl': savedImageUrl,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory DrawingEntity.fromJson(Map<String, dynamic> json) {
    return DrawingEntity(
      id: json['id'] as String,
      notebookId: json['notebookId'] as String,
      pageId: json['pageId'] as String,
      strokes: (json['strokes'] as List?)?.map((s) => DrawingStroke.fromJson(s)).toList() ?? [],
      savedImageUrl: json['savedImageUrl'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  @override
  List<Object?> get props => [id, notebookId, pageId];
}
