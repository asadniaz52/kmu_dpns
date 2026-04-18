import 'package:equatable/equatable.dart';
import '../../domain/entities/drawing_entity.dart';

abstract class CanvasEvent extends Equatable {
  const CanvasEvent();

  @override
  List<Object?> get props => [];
}

class CanvasDrawingStarted extends CanvasEvent {
  final DrawingPoint point;
  const CanvasDrawingStarted(this.point);
  @override
  List<Object?> get props => [point];
}

class CanvasDrawingUpdated extends CanvasEvent {
  final DrawingPoint point;
  const CanvasDrawingUpdated(this.point);
  @override
  List<Object?> get props => [point];
}

class CanvasDrawingEnded extends CanvasEvent {
  const CanvasDrawingEnded();
}

class CanvasColorChanged extends CanvasEvent {
  final int colorValue;
  const CanvasColorChanged(this.colorValue);
  @override
  List<Object?> get props => [colorValue];
}

class CanvasBrushSizeChanged extends CanvasEvent {
  final double size;
  const CanvasBrushSizeChanged(this.size);
  @override
  List<Object?> get props => [size];
}

class CanvasUndoRequested extends CanvasEvent {
  const CanvasUndoRequested();
}

class CanvasRedoRequested extends CanvasEvent {
  const CanvasRedoRequested();
}

class CanvasClearRequested extends CanvasEvent {
  const CanvasClearRequested();
}

class CanvasTemplateLoaded extends CanvasEvent {
  final String templateId;
  const CanvasTemplateLoaded(this.templateId);
  @override
  List<Object?> get props => [templateId];
}

class CanvasSaveRequested extends CanvasEvent {
  final String notebookId;
  final String pageId;
  const CanvasSaveRequested({required this.notebookId, required this.pageId});
  @override
  List<Object?> get props => [notebookId, pageId];
}

class CanvasModeChanged extends CanvasEvent {
  final DrawMode mode;
  const CanvasModeChanged(this.mode);
  @override
  List<Object?> get props => [mode];
}

class CanvasLabelAdded extends CanvasEvent {
  final DrawingPoint point;
  final String text;
  const CanvasLabelAdded({required this.point, required this.text});
  @override
  List<Object?> get props => [point, text];
}

/// Drawing modes — includes freehand + geometric shapes
enum DrawMode {
  pen,
  highlighter,
  eraser,
  text,
  label,
  // Shape modes
  shapeLine,
  shapeRectangle,
  shapeCircle,
  shapeOval,
  shapeTriangle,
  shapeArrow,
  shapeStar,
  shapeHeart,
  shapeLungs,
  shapeBone,
}

/// Helper extension
extension DrawModeX on DrawMode {
  bool get isShape => index >= DrawMode.shapeLine.index;

  ShapeType get toShapeType {
    switch (this) {
      case DrawMode.shapeLine: return ShapeType.line;
      case DrawMode.shapeRectangle: return ShapeType.rectangle;
      case DrawMode.shapeCircle: return ShapeType.circle;
      case DrawMode.shapeOval: return ShapeType.oval;
      case DrawMode.shapeTriangle: return ShapeType.triangle;
      case DrawMode.shapeArrow: return ShapeType.arrow;
      case DrawMode.shapeStar: return ShapeType.star;
      case DrawMode.shapeHeart: return ShapeType.heart;
      case DrawMode.shapeLungs: return ShapeType.lungs;
      case DrawMode.shapeBone: return ShapeType.bone;
      default: return ShapeType.none;
    }
  }
}
