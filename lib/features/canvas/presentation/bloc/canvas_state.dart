import 'dart:ui';
import 'package:equatable/equatable.dart';
import '../../domain/entities/drawing_entity.dart';
import 'canvas_event.dart';

abstract class CanvasState extends Equatable {
  const CanvasState();

  @override
  List<Object?> get props => [];
}

class CanvasInitial extends CanvasState {
  const CanvasInitial();
}

class CanvasActive extends CanvasState {
  final List<DrawingStroke> strokes;
  final List<DrawingStroke> redoStack;
  final int currentColor;
  final double brushSize;
  final DrawMode mode;
  final bool isSaving;
  final String? templateImagePath;
  // Shape preview — transient start/end during drag
  final Offset? shapeStart;
  final Offset? shapeEnd;

  const CanvasActive({
    this.strokes = const [],
    this.redoStack = const [],
    this.currentColor = 0xFF000000,
    this.brushSize = 3.0,
    this.mode = DrawMode.pen,
    this.isSaving = false,
    this.templateImagePath,
    this.shapeStart,
    this.shapeEnd,
  });

  bool get canUndo => strokes.isNotEmpty;
  bool get canRedo => redoStack.isNotEmpty;

  CanvasActive copyWith({
    List<DrawingStroke>? strokes,
    List<DrawingStroke>? redoStack,
    int? currentColor,
    double? brushSize,
    DrawMode? mode,
    bool? isSaving,
    String? templateImagePath,
    Offset? shapeStart,
    Offset? shapeEnd,
    bool clearShapePreview = false,
  }) {
    return CanvasActive(
      strokes: strokes ?? this.strokes,
      redoStack: redoStack ?? this.redoStack,
      currentColor: currentColor ?? this.currentColor,
      brushSize: brushSize ?? this.brushSize,
      mode: mode ?? this.mode,
      isSaving: isSaving ?? this.isSaving,
      templateImagePath: templateImagePath ?? this.templateImagePath,
      shapeStart: clearShapePreview ? null : (shapeStart ?? this.shapeStart),
      shapeEnd: clearShapePreview ? null : (shapeEnd ?? this.shapeEnd),
    );
  }

  @override
  List<Object?> get props => [strokes, redoStack, currentColor, brushSize, mode, isSaving, shapeStart, shapeEnd];
}

class CanvasSaved extends CanvasState {
  final String savedUrl;
  const CanvasSaved({required this.savedUrl});

  @override
  List<Object?> get props => [savedUrl];
}

class CanvasError extends CanvasState {
  final String message;
  const CanvasError({required this.message});

  @override
  List<Object?> get props => [message];
}
