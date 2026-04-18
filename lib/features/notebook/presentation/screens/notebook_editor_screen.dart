import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/constants/app_colors.dart';
import '../bloc/notebook_bloc.dart';
import '../bloc/notebook_event.dart';
import '../bloc/notebook_state.dart';
import '../../domain/entities/notebook_entity.dart';
import '../../../canvas/presentation/bloc/canvas_bloc.dart';
import '../../../canvas/presentation/bloc/canvas_event.dart';
import '../../../canvas/presentation/bloc/canvas_state.dart';
import '../../../canvas/domain/entities/drawing_entity.dart';

class NotebookEditorScreen extends StatefulWidget {
  const NotebookEditorScreen({super.key});

  @override
  State<NotebookEditorScreen> createState() => _NotebookEditorScreenState();
}

class _NotebookEditorScreenState extends State<NotebookEditorScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotebookBloc, NotebookState>(
      builder: (context, state) {
        final notebook = state is NotebooksLoaded ? state.selectedNotebook : null;
        if (notebook == null) {
          return Scaffold(
            backgroundColor: AppColors.bgDark,
            appBar: AppBar(
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
                onPressed: () => context.pop(),
              ),
            ),
            body: const Center(
              child: Text('No notebook selected',
                  style: TextStyle(color: AppColors.textSecondary)),
            ),
          );
        }
        return _buildEditor(context, notebook);
      },
    );
  }

  Widget _buildEditor(BuildContext context, NotebookEntity notebook) {
    final subjectColor = _subjectColor(notebook.subject);

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        backgroundColor: AppColors.bgSurface,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: AppColors.textPrimary, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              notebook.title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: subjectColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  notebook.subjectName,
                  style: TextStyle(
                    color: subjectColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          _statusBadge(notebook),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.save_outlined, color: AppColors.kmuGreen),
            onPressed: () => _save(notebook),
            tooltip: 'Save',
          ),
          const SizedBox(width: 4),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.kmuGreen,
          labelColor: AppColors.kmuGreen,
          unselectedLabelColor: AppColors.textSecondary,
          labelStyle:
              const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          tabs: const [
            Tab(icon: Icon(Icons.edit_note_rounded, size: 18), text: 'Notes'),
            Tab(icon: Icon(Icons.brush_rounded, size: 18), text: 'Drawing'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _NotesTab(controller: _notesController, notebook: notebook),
          BlocProvider.value(
            value: context.read<CanvasBloc>(),
            child: const _DrawingTab(),
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(NotebookEntity notebook) {
    Color color;
    switch (notebook.status) {
      case NotebookStatus.draft:
        color = AppColors.textSecondary;
        break;
      case NotebookStatus.submitted:
        color = AppColors.info;
        break;
      case NotebookStatus.graded:
        color = AppColors.kmuGold;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      margin: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        notebook.statusLabel,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color _subjectColor(NotebookSubject subject) {
    switch (subject) {
      case NotebookSubject.anatomy: return AppColors.anatomy;
      case NotebookSubject.physiology: return AppColors.physiology;
      case NotebookSubject.microbiology: return AppColors.microbiology;
    }
  }

  void _save(NotebookEntity notebook) {
    // 1. Update text content
    context.read<NotebookBloc>().add(NotebookUpdateRequested(
      notebookId: notebook.id,
      description: _notesController.text,
    ));

    // 2. Trigger Canvas save
    final canvasState = context.read<CanvasBloc>().state;
    if (canvasState is CanvasActive) {
      context.read<CanvasBloc>().add(CanvasSaveRequested(
        notebookId: notebook.id,
        pageId: 'default',
      ));
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
            SizedBox(width: 10),
            Text('Notebook saved successfully'),
          ],
        ),
        backgroundColor: AppColors.kmuGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

// ─── Notes Tab (FIXED OVERFLOW) ────────────────────────────────────────────────

class _NotesTab extends StatelessWidget {
  final TextEditingController controller;
  final NotebookEntity notebook;

  const _NotesTab({required this.controller, required this.notebook});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionCard(
            context,
            title: '🎯 Aim',
            hint: 'State the purpose of this practical...',
            minLines: 2,
          ),
          const SizedBox(height: 12),
          _buildSectionCard(
            context,
            title: '🔬 Procedure',
            hint: 'Describe the steps taken in this experiment...',
            minLines: 4,
          ),
          const SizedBox(height: 12),
          _buildSectionCard(
            context,
            title: '📊 Observations',
            hint: 'Record your observations and measurements...',
            minLines: 3,
          ),
          const SizedBox(height: 12),
          _buildSectionCard(
            context,
            title: '✅ Conclusion',
            hint: 'Summarize your findings...',
            minLines: 2,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSectionCard(
    BuildContext context, {
    required String title,
    required String hint,
    int minLines = 2,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF30363D)),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            maxLines: null,
            minLines: minLines,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              height: 1.6,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 13,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
              isDense: true,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Drawing Tab (FIXED OVERFLOW + SHAPES) ────────────────────────────────────

class _DrawingTab extends StatelessWidget {
  const _DrawingTab();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const _DrawingToolbar(),
        Expanded(child: _DrawingCanvas()),
      ],
    );
  }
}

// ─── Redesigned Toolbar ───────────────────────────────────────────────────────

class _DrawingToolbar extends StatefulWidget {
  const _DrawingToolbar();

  @override
  State<_DrawingToolbar> createState() => _DrawingToolbarState();
}

class _DrawingToolbarState extends State<_DrawingToolbar> {
  bool _shapesExpanded = false;

  static const _colors = [
    0xFF000000, 0xFF1565C0, 0xFFB71C1C, 0xFF2E7D32,
    0xFFE65100, 0xFF6A1B9A, 0xFF795548, 0xFFFFFFFF,
  ];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CanvasBloc, CanvasState>(
      builder: (context, state) {
        final active = state is CanvasActive ? state : const CanvasActive();
        return Container(
          color: AppColors.bgSurface,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // --- Row 1: Tools + Shapes Toggle ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _modeBtn(context, active, DrawMode.pen, Icons.edit_rounded, 'Pen'),
                      _modeBtn(context, active, DrawMode.highlighter, Icons.highlight_rounded, 'Highlight'),
                      _modeBtn(context, active, DrawMode.eraser, Icons.auto_fix_normal_rounded, 'Eraser'),
                      _modeBtn(context, active, DrawMode.label, Icons.text_fields_rounded, 'Label'),
                      const SizedBox(width: 4),
                      _divider(),
                      const SizedBox(width: 4),
                      // Shapes toggle
                      Tooltip(
                        message: 'Shapes',
                        child: GestureDetector(
                          onTap: () => setState(() => _shapesExpanded = !_shapesExpanded),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            width: 36, height: 36,
                            decoration: BoxDecoration(
                              color: (_shapesExpanded || active.mode.isShape)
                                  ? AppColors.kmuGreen.withOpacity(0.15)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: (_shapesExpanded || active.mode.isShape)
                                    ? AppColors.kmuGreen : Colors.transparent,
                                width: 1.5,
                              ),
                            ),
                            child: Icon(
                              Icons.category_rounded,
                              color: (_shapesExpanded || active.mode.isShape)
                                  ? AppColors.kmuGreen : AppColors.textSecondary,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                      if (active.mode.isShape) ...[
                        const SizedBox(width: 4),
                        _divider(),
                        const SizedBox(width: 4),
                      ],
                      // Show selected shape inline
                      if (active.mode.isShape)
                        _modeBtn(context, active, active.mode,
                            _shapeIcon(active.mode), _shapeLabel(active.mode)),
                      const SizedBox(width: 8),
                      _divider(),
                      const SizedBox(width: 4),
                      // Undo / Redo / Clear
                      _iconBtn(context, Icons.undo_rounded, active.canUndo,
                          () => context.read<CanvasBloc>().add(const CanvasUndoRequested())),
                      _iconBtn(context, Icons.redo_rounded, active.canRedo,
                          () => context.read<CanvasBloc>().add(const CanvasRedoRequested())),
                      _iconBtn(context, Icons.delete_outline_rounded, active.strokes.isNotEmpty,
                          () => _confirmClear(context)),
                    ],
                  ),
                ),
              ),
              // --- Shapes palette (expandable) ---
              if (_shapesExpanded)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: Color(0xFF30363D), width: 0.5)),
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _shapeBtn(context, active, DrawMode.shapeLine, Icons.horizontal_rule_rounded, 'Line'),
                        _shapeBtn(context, active, DrawMode.shapeRectangle, Icons.rectangle_outlined, 'Rectangle'),
                        _shapeBtn(context, active, DrawMode.shapeCircle, Icons.circle_outlined, 'Circle'),
                        _shapeBtn(context, active, DrawMode.shapeOval, Icons.lens_outlined, 'Oval'),
                        _shapeBtn(context, active, DrawMode.shapeTriangle, Icons.change_history_rounded, 'Triangle'),
                        _shapeBtn(context, active, DrawMode.shapeArrow, Icons.arrow_right_alt_rounded, 'Arrow'),
                        _shapeBtn(context, active, DrawMode.shapeStar, Icons.star_outline_rounded, 'Star'),
                        _shapeBtn(context, active, DrawMode.shapeHeart, Icons.favorite_border_rounded, 'Heart'),
                        _shapeBtn(context, active, DrawMode.shapeLungs, Icons.air_rounded, 'Lungs'),
                        _shapeBtn(context, active, DrawMode.shapeBone, Icons.gesture_rounded, 'Bone'),
                      ],
                    ),
                  ),
                ),
              // --- Row 2: Colors + Brush Size ---
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: Color(0xFF30363D), width: 0.5)),
                ),
                child: Row(
                  children: [
                    // Color palette
                    Expanded(
                      child: SizedBox(
                        height: 28,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _colors.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 6),
                          itemBuilder: (ctx, i) {
                            final c = _colors[i];
                            final isSelected = c == active.currentColor &&
                                active.mode != DrawMode.eraser;
                            return GestureDetector(
                              onTap: () {
                                context.read<CanvasBloc>().add(CanvasColorChanged(c));
                                if (active.mode == DrawMode.eraser) {
                                  context.read<CanvasBloc>().add(const CanvasModeChanged(DrawMode.pen));
                                }
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                width: isSelected ? 28 : 24,
                                height: isSelected ? 28 : 24,
                                decoration: BoxDecoration(
                                  color: Color(c),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSelected ? AppColors.kmuGreen : Colors.white24,
                                    width: isSelected ? 2.5 : 1,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Brush size slider
                    SizedBox(
                      width: 100,
                      child: SliderTheme(
                        data: SliderThemeData(
                          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                          trackHeight: 3,
                          activeTrackColor: AppColors.kmuGreen,
                          inactiveTrackColor: AppColors.textMuted.withOpacity(0.3),
                          thumbColor: AppColors.kmuGreen,
                          overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                        ),
                        child: Slider(
                          min: 1,
                          max: 20,
                          value: active.brushSize,
                          onChanged: (v) =>
                              context.read<CanvasBloc>().add(CanvasBrushSizeChanged(v)),
                        ),
                      ),
                    ),
                    // Size label
                    SizedBox(
                      width: 28,
                      child: Text(
                        active.brushSize.round().toString(),
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _divider() {
    return Container(width: 1, height: 24, color: const Color(0xFF30363D));
  }

  Widget _modeBtn(BuildContext context, CanvasActive state, DrawMode mode,
      IconData icon, String tooltip) {
    final isActive = state.mode == mode;
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: () => context.read<CanvasBloc>().add(CanvasModeChanged(mode)),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 36, height: 36,
          margin: const EdgeInsets.only(right: 4),
          decoration: BoxDecoration(
            color: isActive ? AppColors.kmuGreen.withOpacity(0.15) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isActive ? AppColors.kmuGreen : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Icon(icon,
              color: isActive ? AppColors.kmuGreen : AppColors.textSecondary,
              size: 18),
        ),
      ),
    );
  }

  Widget _shapeBtn(BuildContext context, CanvasActive state, DrawMode mode,
      IconData icon, String label) {
    final isActive = state.mode == mode;
    return Tooltip(
      message: label,
      child: GestureDetector(
        onTap: () {
          context.read<CanvasBloc>().add(CanvasModeChanged(mode));
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.only(right: 6),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: isActive ? AppColors.kmuGreen.withOpacity(0.15) : AppColors.bgCard,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isActive ? AppColors.kmuGreen : const Color(0xFF30363D),
              width: isActive ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon,
                  color: isActive ? AppColors.kmuGreen : AppColors.textSecondary,
                  size: 16),
              const SizedBox(width: 6),
              Text(label,
                  style: TextStyle(
                    color: isActive ? AppColors.kmuGreen : AppColors.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  )),
            ],
          ),
        ),
      ),
    );
  }

  IconData _shapeIcon(DrawMode mode) {
    switch (mode) {
      case DrawMode.shapeLine: return Icons.horizontal_rule_rounded;
      case DrawMode.shapeRectangle: return Icons.rectangle_outlined;
      case DrawMode.shapeCircle: return Icons.circle_outlined;
      case DrawMode.shapeOval: return Icons.lens_outlined;
      case DrawMode.shapeTriangle: return Icons.change_history_rounded;
      case DrawMode.shapeArrow: return Icons.arrow_right_alt_rounded;
      case DrawMode.shapeStar: return Icons.star_outline_rounded;
      case DrawMode.shapeHeart: return Icons.favorite_border_rounded;
      case DrawMode.shapeLungs: return Icons.air_rounded;
      case DrawMode.shapeBone: return Icons.gesture_rounded;
      default: return Icons.category_rounded;
    }
  }

  String _shapeLabel(DrawMode mode) {
    switch (mode) {
      case DrawMode.shapeLine: return 'Line';
      case DrawMode.shapeRectangle: return 'Rectangle';
      case DrawMode.shapeCircle: return 'Circle';
      case DrawMode.shapeOval: return 'Oval';
      case DrawMode.shapeTriangle: return 'Triangle';
      case DrawMode.shapeArrow: return 'Arrow';
      case DrawMode.shapeStar: return 'Star';
      case DrawMode.shapeHeart: return 'Heart';
      case DrawMode.shapeLungs: return 'Lungs';
      case DrawMode.shapeBone: return 'Bone';
      default: return 'Shape';
    }
  }

  Widget _iconBtn(BuildContext context, IconData icon, bool enabled, VoidCallback onTap) {
    return IconButton(
      onPressed: enabled ? onTap : null,
      icon: Icon(icon,
          color: enabled ? AppColors.textSecondary : AppColors.textMuted,
          size: 20),
      padding: const EdgeInsets.all(6),
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
    );
  }

  void _confirmClear(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Clear Canvas?',
            style: TextStyle(color: AppColors.textPrimary)),
        content: const Text('This will erase all your drawings.',
            style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              context.read<CanvasBloc>().add(const CanvasClearRequested());
              Navigator.pop(ctx);
            },
            child: const Text('Clear', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

// ─── Drawing Canvas with Shape Rendering ──────────────────────────────────────

class _DrawingCanvas extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CanvasBloc, CanvasState>(
      builder: (context, state) {
        final active = state is CanvasActive ? state : const CanvasActive();
        return Container(
          color: const Color(0xFFFAFAFA),
          child: GestureDetector(
            onTapUp: (d) {
              if (active.mode == DrawMode.label) {
                _showLabelDialog(context, d.localPosition);
              }
            },
            onPanStart: (d) {
              final pt = DrawingPoint(
                offset: d.localPosition,
                color: active.currentColor,
                size: active.brushSize,
              );
              context.read<CanvasBloc>().add(CanvasDrawingStarted(pt));
            },
            onPanUpdate: (d) {
              final pt = DrawingPoint(
                offset: d.localPosition,
                color: active.currentColor,
                size: active.brushSize,
              );
              context.read<CanvasBloc>().add(CanvasDrawingUpdated(pt));
            },
            onPanEnd: (_) =>
                context.read<CanvasBloc>().add(const CanvasDrawingEnded()),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (active.templateImagePath != null)
                  Center(
                    child: Opacity(
                      opacity: 0.25,
                      child: SvgPicture.asset(
                        active.templateImagePath!,
                        width: 300,
                      ),
                    ),
                  ),
                CustomPaint(
                  painter: _StrokePainter(
                    strokes: active.strokes,
                    shapePreviewStart: active.shapeStart,
                    shapePreviewEnd: active.shapeEnd,
                    shapePreviewMode: active.mode,
                    previewColor: active.currentColor,
                    previewSize: active.brushSize,
                  ),
                  child: const SizedBox.expand(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showLabelDialog(BuildContext context, Offset position) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Add Label', style: TextStyle(color: AppColors.textPrimary)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 15),
          decoration: InputDecoration(
            hintText: 'Enter text here...',
            hintStyle: const TextStyle(color: AppColors.textMuted),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.textMuted.withOpacity(0.3)),
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.kmuGreen),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (ctrl.text.isNotEmpty) {
                context.read<CanvasBloc>().add(CanvasLabelAdded(
                  point: DrawingPoint(offset: position, color: 0, size: 0),
                  text: ctrl.text,
                ));
              }
              Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

// ─── Stroke + Shape Painter ───────────────────────────────────────────────────

class _StrokePainter extends CustomPainter {
  final List<DrawingStroke> strokes;
  final Offset? shapePreviewStart;
  final Offset? shapePreviewEnd;
  final DrawMode shapePreviewMode;
  final int previewColor;
  final double previewSize;

  _StrokePainter({
    required this.strokes,
    this.shapePreviewStart,
    this.shapePreviewEnd,
    this.shapePreviewMode = DrawMode.pen,
    this.previewColor = 0xFF000000,
    this.previewSize = 3.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Grid
    final gridPaint = Paint()
      ..color = const Color(0xFFE8E8E8)
      ..strokeWidth = 0.5;
    const spacing = 24.0;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Draw all committed strokes
    for (final stroke in strokes) {
      _drawStroke(canvas, stroke);
    }

    // Draw live shape preview
    if (shapePreviewMode.isShape &&
        shapePreviewStart != null &&
        shapePreviewEnd != null) {
      final previewPaint = Paint()
        ..color = Color(previewColor).withOpacity(0.5)
        ..strokeWidth = previewSize
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      _drawShape(canvas, shapePreviewStart!, shapePreviewEnd!,
          shapePreviewMode.toShapeType, previewPaint);
    }
  }

  void _drawStroke(Canvas canvas, DrawingStroke stroke) {
    // --- Shape strokes ---
    if (stroke.shapeType != ShapeType.none && stroke.points.length >= 2) {
      final paint = Paint()
        ..color = Color(stroke.color)
        ..strokeWidth = stroke.size
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      _drawShape(canvas, stroke.points.first.offset, stroke.points.last.offset,
          stroke.shapeType, paint);
      return;
    }

    // --- Text labels ---
    if (stroke.text != null && stroke.points.isNotEmpty) {
      final pt = stroke.points.first.offset;
      final textSpan = TextSpan(
        text: stroke.text,
        style: TextStyle(
          color: Color(stroke.color),
          fontSize: stroke.size * 3 + 12,
          fontWeight: FontWeight.w700,
        ),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      final rect = Rect.fromCenter(
        center: Offset(pt.dx + textPainter.width / 2, pt.dy),
        width: textPainter.width + 8,
        height: textPainter.height + 4,
      );
      final bgPaint = Paint()
        ..color = Colors.white.withOpacity(0.8)
        ..style = PaintingStyle.fill;
      canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(4)), bgPaint);
      textPainter.paint(canvas, Offset(pt.dx, pt.dy - textPainter.height / 2));
      return;
    }

    // --- Freehand / eraser ---
    if (stroke.points.isEmpty) return;
    final paint = Paint()
      ..color = stroke.isEraser ? const Color(0xFFFAFAFA) : Color(stroke.color)
      ..strokeWidth = stroke.size
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke
      ..blendMode = stroke.isEraser ? BlendMode.clear : BlendMode.srcOver;

    if (stroke.points.length == 1) {
      final dotPaint = Paint()
        ..color = stroke.isEraser ? const Color(0xFFFAFAFA) : Color(stroke.color)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(stroke.points.first.offset, stroke.size / 2, dotPaint);
      return;
    }

    final path = Path();
    path.moveTo(stroke.points.first.offset.dx, stroke.points.first.offset.dy);
    for (int i = 1; i < stroke.points.length; i++) {
      final prev = stroke.points[i - 1].offset;
      final curr = stroke.points[i].offset;
      final mid = Offset((prev.dx + curr.dx) / 2, (prev.dy + curr.dy) / 2);
      path.quadraticBezierTo(prev.dx, prev.dy, mid.dx, mid.dy);
    }
    canvas.drawPath(path, paint);
  }

  void _drawShape(Canvas canvas, Offset start, Offset end,
      ShapeType type, Paint paint) {
    switch (type) {
      case ShapeType.line:
        canvas.drawLine(start, end, paint);
        break;
      case ShapeType.rectangle:
        canvas.drawRect(Rect.fromPoints(start, end), paint);
        break;
      case ShapeType.circle:
        final center = Offset((start.dx + end.dx) / 2, (start.dy + end.dy) / 2);
        final radius = (start - end).distance / 2;
        canvas.drawCircle(center, radius, paint);
        break;
      case ShapeType.oval:
        canvas.drawOval(Rect.fromPoints(start, end), paint);
        break;
      case ShapeType.triangle:
        final path = Path();
        final midX = (start.dx + end.dx) / 2;
        path.moveTo(midX, start.dy);               // top center
        path.lineTo(end.dx, end.dy);                // bottom right
        path.lineTo(start.dx, end.dy);              // bottom left
        path.close();
        canvas.drawPath(path, paint);
        break;
      case ShapeType.arrow:
        canvas.drawLine(start, end, paint);
        // Arrowhead
        final angle = math.atan2(end.dy - start.dy, end.dx - start.dx);
        const arrowLen = 14.0;
        const arrowAngle = math.pi / 6;
        final p1 = Offset(
          end.dx - arrowLen * math.cos(angle - arrowAngle),
          end.dy - arrowLen * math.sin(angle - arrowAngle),
        );
        final p2 = Offset(
          end.dx - arrowLen * math.cos(angle + arrowAngle),
          end.dy - arrowLen * math.sin(angle + arrowAngle),
        );
        final arrowPath = Path()
          ..moveTo(end.dx, end.dy)
          ..lineTo(p1.dx, p1.dy)
          ..moveTo(end.dx, end.dy)
          ..lineTo(p2.dx, p2.dy);
        canvas.drawPath(arrowPath, paint);
        break;
      case ShapeType.star:
        _drawStar(canvas, start, end, paint);
        break;
      case ShapeType.heart:
        _drawHeart(canvas, start, end, paint);
        break;
      case ShapeType.lungs:
        _drawLungs(canvas, start, end, paint);
        break;
      case ShapeType.bone:
        _drawBone(canvas, start, end, paint);
        break;
      case ShapeType.none:
        break;
    }
  }

  void _drawHeart(Canvas canvas, Offset start, Offset end, Paint paint) {
    final rect = Rect.fromPoints(start, end);
    final path = Path();
    final width = rect.width;
    final height = rect.height;

    path.moveTo(rect.left + width / 2, rect.top + height * 0.3);
    // Left curve
    path.cubicTo(
      rect.left + width * 0.2, rect.top - height * 0.1,
      rect.left - width * 0.2, rect.top + height * 0.6,
      rect.left + width / 2, rect.bottom,
    );
    // Right curve
    path.cubicTo(
      rect.right + width * 0.2, rect.top + height * 0.6,
      rect.right - width * 0.2, rect.top - height * 0.1,
      rect.left + width / 2, rect.top + height * 0.3,
    );
    canvas.drawPath(path, paint);
  }

  void _drawLungs(Canvas canvas, Offset start, Offset end, Paint paint) {
    final rect = Rect.fromPoints(start, end);
    final path = Path();
    final w = rect.width;
    final h = rect.height;

    // Left Lung
    path.addOval(Rect.fromLTWH(rect.left, rect.top + h * 0.1, w * 0.45, h * 0.8));
    // Right Lung
    path.addOval(Rect.fromLTWH(rect.left + w * 0.55, rect.top + h * 0.1, w * 0.45, h * 0.8));
    
    // Trachea
    path.moveTo(rect.left + w * 0.5, rect.top);
    path.lineTo(rect.left + w * 0.5, rect.top + h * 0.3);
    
    canvas.drawPath(path, paint);
  }

  void _drawBone(Canvas canvas, Offset start, Offset end, Paint paint) {
    final rect = Rect.fromPoints(start, end);
    final path = Path();
    final w = rect.width;
    final h = rect.height;
    
    final boneW = w * 0.3;
    final headR = w * 0.2;

    // Shaft
    path.addRect(Rect.fromLTWH(rect.left + (w - boneW) / 2, rect.top + headR, boneW, h - headR * 2));
    
    // Heads (simplified as circles/ovals)
    path.addOval(Rect.fromLTWH(rect.left + w * 0.1, rect.top, headR * 2, headR * 1.5));
    path.addOval(Rect.fromLTWH(rect.left + w * 0.5, rect.top, headR * 2, headR * 1.5));
    
    path.addOval(Rect.fromLTWH(rect.left + w * 0.1, rect.bottom - headR * 1.5, headR * 2, headR * 1.5));
    path.addOval(Rect.fromLTWH(rect.left + w * 0.5, rect.bottom - headR * 1.5, headR * 2, headR * 1.5));

    canvas.drawPath(path, paint);
  }

  void _drawStar(Canvas canvas, Offset start, Offset end, Paint paint) {
    final center = Offset((start.dx + end.dx) / 2, (start.dy + end.dy) / 2);
    final outerRadius = (start - end).distance / 2;
    final innerRadius = outerRadius * 0.4;
    const points = 5;
    final path = Path();

    for (int i = 0; i < points * 2; i++) {
      final radius = i.isEven ? outerRadius : innerRadius;
      final angle = (math.pi / points) * i - math.pi / 2;
      final x = center.dx + radius * math.cos(angle);
      final y = center.dy + radius * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _StrokePainter old) =>
      old.strokes != strokes ||
      old.shapePreviewStart != shapePreviewStart ||
      old.shapePreviewEnd != shapePreviewEnd;
}
