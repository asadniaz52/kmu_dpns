
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/drawing_entity.dart';
import '../../../../features/notebook/domain/repositories/notebook_repository.dart';
import 'canvas_event.dart';
import 'canvas_state.dart';

class CanvasBloc extends Bloc<CanvasEvent, CanvasState> {
  final NotebookRepository repository;

  CanvasBloc({required this.repository}) : super(const CanvasInitial()) {
    on<CanvasDrawingStarted>(_onDrawingStarted);
    on<CanvasDrawingUpdated>(_onDrawingUpdated);
    on<CanvasDrawingEnded>(_onDrawingEnded);
    on<CanvasColorChanged>(_onColorChanged);
    on<CanvasBrushSizeChanged>(_onBrushSizeChanged);
    on<CanvasUndoRequested>(_onUndoRequested);
    on<CanvasRedoRequested>(_onRedoRequested);
    on<CanvasClearRequested>(_onClearRequested);
    on<CanvasModeChanged>(_onModeChanged);
    on<CanvasTemplateLoaded>(_onTemplateLoaded);
    on<CanvasLabelAdded>(_onLabelAdded);
    on<CanvasSaveRequested>(_onSaveRequested);
  }

  CanvasActive get _activeState {
    if (state is CanvasActive) return state as CanvasActive;
    return const CanvasActive();
  }

  void _onDrawingStarted(CanvasDrawingStarted event, Emitter<CanvasState> emit) {
    final current = _activeState;
    if (current.mode == DrawMode.label) return;

    // --- Shape mode ---
    if (current.mode.isShape) {
      emit(current.copyWith(
        shapeStart: event.point.offset,
        shapeEnd: event.point.offset,
      ));
      return;
    }

    // --- Freehand / eraser ---
    final newStroke = DrawingStroke(
      points: [event.point],
      color: current.mode == DrawMode.eraser ? 0xFFFFFFFF : current.currentColor,
      size: current.mode == DrawMode.highlighter ? current.brushSize * 4 : current.brushSize,
      isEraser: current.mode == DrawMode.eraser,
    );
    emit(current.copyWith(
      strokes: [...current.strokes, newStroke],
      redoStack: [],
    ));
  }

  void _onDrawingUpdated(CanvasDrawingUpdated event, Emitter<CanvasState> emit) {
    final current = _activeState;

    // --- Shape mode: update preview endpoint ---
    if (current.mode.isShape) {
      emit(current.copyWith(shapeEnd: event.point.offset));
      return;
    }

    // --- Freehand ---
    if (current.strokes.isEmpty || current.mode == DrawMode.label) return;
    final strokes = List<DrawingStroke>.from(current.strokes);
    final lastStroke = strokes.last;
    strokes[strokes.length - 1] = lastStroke.copyWith(
      points: [...lastStroke.points, event.point],
    );
    emit(current.copyWith(strokes: strokes));
  }

  void _onDrawingEnded(CanvasDrawingEnded event, Emitter<CanvasState> emit) {
    final current = _activeState;

    // --- Finalize shape ---
    if (current.mode.isShape && current.shapeStart != null && current.shapeEnd != null) {
      final start = current.shapeStart!;
      final end = current.shapeEnd!;
      // Don't add if user barely moved (accidental tap)
      if ((start - end).distance < 5) {
        emit(current.copyWith(clearShapePreview: true));
        return;
      }

      final shapeStroke = DrawingStroke(
        points: [
          DrawingPoint(offset: start, color: current.currentColor, size: current.brushSize),
          DrawingPoint(offset: end, color: current.currentColor, size: current.brushSize),
        ],
        color: current.currentColor,
        size: current.brushSize,
        shapeType: current.mode.toShapeType,
      );
      emit(current.copyWith(
        strokes: [...current.strokes, shapeStroke],
        redoStack: [],
        clearShapePreview: true,
      ));
    }
  }

  void _onColorChanged(CanvasColorChanged event, Emitter<CanvasState> emit) {
    emit(_activeState.copyWith(currentColor: event.colorValue));
  }

  void _onBrushSizeChanged(CanvasBrushSizeChanged event, Emitter<CanvasState> emit) {
    emit(_activeState.copyWith(brushSize: event.size));
  }

  void _onUndoRequested(CanvasUndoRequested event, Emitter<CanvasState> emit) {
    final current = _activeState;
    if (!current.canUndo) return;
    final strokes = List<DrawingStroke>.from(current.strokes);
    final undone = strokes.removeLast();
    emit(current.copyWith(
      strokes: strokes,
      redoStack: [...current.redoStack, undone],
    ));
  }

  void _onRedoRequested(CanvasRedoRequested event, Emitter<CanvasState> emit) {
    final current = _activeState;
    if (!current.canRedo) return;
    final redoStack = List<DrawingStroke>.from(current.redoStack);
    final redone = redoStack.removeLast();
    emit(current.copyWith(
      strokes: [...current.strokes, redone],
      redoStack: redoStack,
    ));
  }

  void _onClearRequested(CanvasClearRequested event, Emitter<CanvasState> emit) {
    final current = _activeState;
    emit(current.copyWith(
      strokes: [],
      redoStack: [],
      clearShapePreview: true,
    ));
  }

  void _onModeChanged(CanvasModeChanged event, Emitter<CanvasState> emit) {
    emit(_activeState.copyWith(mode: event.mode, clearShapePreview: true));
  }

  void _onTemplateLoaded(CanvasTemplateLoaded event, Emitter<CanvasState> emit) {
    final imagePath = 'assets/diagrams/${event.templateId}.svg';
    emit(_activeState.copyWith(templateImagePath: imagePath));
  }

  void _onLabelAdded(CanvasLabelAdded event, Emitter<CanvasState> emit) {
    final current = _activeState;
    final newStroke = DrawingStroke(
      points: [event.point],
      color: current.currentColor,
      size: current.brushSize,
      text: event.text,
    );
    emit(current.copyWith(
      strokes: [...current.strokes, newStroke],
      redoStack: [],
    ));
  }

  void _onSaveRequested(CanvasSaveRequested event, Emitter<CanvasState> emit) async {
    final current = _activeState;
    final drawing = DrawingEntity(
      id: '${event.notebookId}_${event.pageId}',
      notebookId: event.notebookId,
      pageId: event.pageId,
      strokes: current.strokes,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    try {
      await repository.saveDrawing(drawing);
    } catch (_) {
      // Handle error gracefully
    }
  }
}
