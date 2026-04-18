import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../notebook/domain/entities/notebook_entity.dart';
import '../../domain/entities/classroom_entity.dart';
import '../../domain/entities/assignment_entity.dart';
import '../bloc/classroom_bloc.dart';
import '../bloc/classroom_event.dart';
import '../bloc/classroom_state.dart';

class ClassroomDetailScreen extends StatefulWidget {
  final String classroomId;
  const ClassroomDetailScreen({super.key, required this.classroomId});

  @override
  State<ClassroomDetailScreen> createState() => _ClassroomDetailScreenState();
}

class _ClassroomDetailScreenState extends State<ClassroomDetailScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ClassroomBloc>().add(LoadAssignments(widget.classroomId));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ClassroomBloc, ClassroomState>(
      listener: (context, state) {
        if (state is ClassroomLoaded && state.successMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.successMessage!),
              backgroundColor: AppColors.kmuGreen,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
        }
      },
      builder: (context, state) {
        final classroom = state is ClassroomLoaded ? state.selectedClassroom : null;
        final assignments = state is ClassroomLoaded ? state.assignments : <AssignmentEntity>[];

        return Scaffold(
          backgroundColor: AppColors.bgDark,
          appBar: AppBar(
            backgroundColor: AppColors.bgSurface,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary, size: 20),
              onPressed: () => context.pop(),
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(classroom?.name ?? 'Classroom', style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w700)),
                if (classroom != null)
                  Text('Code: ${classroom.joinCode} · ${classroom.studentCount} students',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
              ],
            ),
            actions: [
              if (classroom != null)
                IconButton(
                  icon: const Icon(Icons.copy_rounded, color: AppColors.info, size: 20),
                  tooltip: 'Copy Join Code',
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: classroom.joinCode));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Code "${classroom.joinCode}" copied!'), backgroundColor: AppColors.info, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    );
                  },
                ),
            ],
          ),
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Stats
              if (classroom != null)
                SliverToBoxAdapter(child: _buildStats(classroom, assignments)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                  child: Row(
                    children: [
                      const Text('Assignments', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
                      const Spacer(),
                      Text('${assignments.length}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                    ],
                  ),
                ),
              ),
              if (assignments.isEmpty)
                const SliverFillRemaining(
                  child: Center(child: Text('No assignments yet.\nTap + to create one.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary))),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) => _AssignmentCard(assignment: assignments[i], index: i),
                    childCount: assignments.length,
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showCreateAssignmentDialog(context),
            backgroundColor: AppColors.kmuGreen,
            child: const Icon(Icons.add_rounded, color: Colors.white),
          ),
        );
      },
    );
  }

  Widget _buildStats(ClassroomEntity classroom, List<AssignmentEntity> assignments) {
    final subjectColor = _subjectColor(classroom.subject);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        children: [
          _statCard('${classroom.studentCount}', 'Students', Icons.people_rounded, subjectColor),
          const SizedBox(width: 10),
          _statCard('${assignments.length}', 'Assignments', Icons.assignment_rounded, AppColors.kmuGold),
          const SizedBox(width: 10),
          _statCard(classroom.subjectName, 'Subject', Icons.book_rounded, AppColors.info),
        ],
      ),
    );
  }

  Widget _statCard(String value, String label, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(14), border: Border.all(color: color.withOpacity(0.2))),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 6),
            Text(value, style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.w800)),
            Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 10)),
          ],
        ),
      ),
    );
  }

  void _showCreateAssignmentDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    DateTime dueDate = DateTime.now().add(const Duration(days: 7));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bgCard,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: AppColors.textMuted, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 20),
              const Text('New Assignment', style: TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              TextField(controller: titleCtrl, style: const TextStyle(color: AppColors.textPrimary), decoration: const InputDecoration(hintText: 'Assignment title', prefixIcon: Icon(Icons.title_rounded))),
              const SizedBox(height: 12),
              TextField(controller: descCtrl, style: const TextStyle(color: AppColors.textPrimary), maxLines: 3, decoration: const InputDecoration(hintText: 'Description / Instructions', prefixIcon: Padding(padding: EdgeInsets.only(bottom: 48), child: Icon(Icons.description_outlined)))),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: ctx,
                    initialDate: dueDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked != null) setSheetState(() => dueDate = picked);
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(color: AppColors.bgDark, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF30363D))),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_rounded, color: AppColors.textSecondary, size: 18),
                      const SizedBox(width: 12),
                      Text('Due: ${DateFormat('MMM d, yyyy').format(dueDate)}', style: const TextStyle(color: AppColors.textPrimary, fontSize: 14)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    if (titleCtrl.text.trim().isEmpty) return;
                    context.read<ClassroomBloc>().add(CreateAssignment(
                      classroomId: widget.classroomId,
                      title: titleCtrl.text.trim(),
                      description: descCtrl.text.trim(),
                      dueDate: dueDate,
                    ));
                    Navigator.pop(ctx);
                  },
                  child: const Text('Create Assignment', style: TextStyle(fontSize: 15)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _subjectColor(NotebookSubject s) {
    switch (s) {
      case NotebookSubject.anatomy: return AppColors.anatomy;
      case NotebookSubject.physiology: return AppColors.physiology;
      case NotebookSubject.microbiology: return AppColors.microbiology;
    }
  }
}

class _AssignmentCard extends StatelessWidget {
  final AssignmentEntity assignment;
  final int index;

  const _AssignmentCard({required this.assignment, required this.index});

  @override
  Widget build(BuildContext context) {
    final isOverdue = assignment.isOverdue;
    final dueLabelColor = isOverdue ? AppColors.error : AppColors.kmuGreen;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 350 + index * 50),
      curve: Curves.easeOut,
      builder: (ctx, v, child) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 12 * (1 - v)), child: child)),
      child: GestureDetector(
        onTap: () {
          context.read<ClassroomBloc>().add(LoadSubmissions(assignment.id));
          context.push('/teacher/classrooms/${assignment.classroomId}/assignments/${assignment.id}');
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF30363D)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(color: AppColors.kmuGold.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.assignment_rounded, color: AppColors.kmuGold, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(assignment.title, style: const TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w700)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: dueLabelColor.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
                    child: Text(assignment.dueDateLabel, style: TextStyle(color: dueLabelColor, fontSize: 10, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
              if (assignment.description.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(assignment.description, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12), maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.calendar_today_rounded, color: AppColors.textMuted, size: 12),
                  const SizedBox(width: 6),
                  Text('Due ${DateFormat('MMM d, yyyy').format(assignment.dueDate)}', style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                  const Spacer(),
                  const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textMuted, size: 12),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
