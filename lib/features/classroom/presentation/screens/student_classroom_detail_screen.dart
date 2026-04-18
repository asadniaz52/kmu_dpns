import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../notebook/domain/entities/notebook_entity.dart';
import '../../../notebook/presentation/bloc/notebook_bloc.dart';
import '../../../notebook/presentation/bloc/notebook_state.dart';
import '../../domain/entities/assignment_entity.dart';
import '../bloc/classroom_bloc.dart';
import '../bloc/classroom_event.dart';
import '../bloc/classroom_state.dart';

class StudentClassroomDetailScreen extends StatefulWidget {
  final String classroomId;
  const StudentClassroomDetailScreen({super.key, required this.classroomId});

  @override
  State<StudentClassroomDetailScreen> createState() => _StudentClassroomDetailScreenState();
}

class _StudentClassroomDetailScreenState extends State<StudentClassroomDetailScreen> {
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
            SnackBar(content: Text(state.successMessage!), backgroundColor: AppColors.kmuGreen, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          );
        }
        if (state is ClassroomLoaded && state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!), backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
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
            leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary, size: 20), onPressed: () => context.pop()),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(classroom?.name ?? 'Classroom', style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w700)),
                if (classroom != null)
                  Text('by ${classroom.teacherName}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
              ],
            ),
          ),
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                  child: Row(
                    children: [
                      const Text('Assignments', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: AppColors.kmuGold.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
                        child: Text('${assignments.length} total', style: const TextStyle(color: AppColors.kmuGold, fontSize: 11, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ),
              ),
              if (assignments.isEmpty)
                const SliverFillRemaining(child: Center(child: Text('No assignments posted yet.', style: TextStyle(color: AppColors.textSecondary))))
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) => _StudentAssignmentCard(
                      assignment: assignments[i],
                      classroomId: widget.classroomId,
                      index: i,
                    ),
                    childCount: assignments.length,
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        );
      },
    );
  }
}

class _StudentAssignmentCard extends StatelessWidget {
  final AssignmentEntity assignment;
  final String classroomId;
  final int index;

  const _StudentAssignmentCard({required this.assignment, required this.classroomId, required this.index});

  @override
  Widget build(BuildContext context) {
    final isOverdue = assignment.isOverdue;
    final dueLabelColor = isOverdue ? AppColors.error : AppColors.kmuGreen;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 350 + index * 50),
      curve: Curves.easeOut,
      builder: (ctx, v, child) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 12 * (1 - v)), child: child)),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF30363D))),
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(assignment.title, style: const TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text('Due ${DateFormat('MMM d, yyyy').format(assignment.dueDate)}', style: TextStyle(color: dueLabelColor, fontSize: 11, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: dueLabelColor.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
                  child: Text(assignment.dueDateLabel, style: TextStyle(color: dueLabelColor, fontSize: 10, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            if (assignment.description.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(assignment.description, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: isOverdue ? null : () => _showSubmitDialog(context),
                icon: Icon(isOverdue ? Icons.lock_rounded : Icons.upload_rounded, size: 16),
                label: Text(isOverdue ? 'Submission Closed' : 'Submit Practical', style: const TextStyle(fontSize: 13)),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  backgroundColor: isOverdue ? AppColors.textMuted : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSubmitDialog(BuildContext context) {
    // Get student's notebooks from NotebookBloc
    final notebookState = context.read<NotebookBloc>().state;
    final notebooks = notebookState is NotebooksLoaded ? notebookState.allNotebooks : <NotebookEntity>[];

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.bgCard,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: AppColors.textMuted, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 20),
            const Text('Select Notebook to Submit', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('Choose the practical notebook for "${assignment.title}"', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            
            const SizedBox(height: 16),
            ListTile(
              leading: Container(
                width: 40, height: 40,
                decoration: BoxDecoration(color: AppColors.info.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.upload_file_rounded, color: AppColors.info),
              ),
              title: const Text('Upload Document', style: TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w600)),
              subtitle: const Text('PDF, DOC, DOCX, or Image', style: TextStyle(color: AppColors.info, fontSize: 11)),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textMuted, size: 16),
              onTap: () async {
                Navigator.pop(ctx);
                final result = await FilePicker.platform.pickFiles(
                  type: FileType.custom,
                  allowedExtensions: ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png'],
                );
                
                if (result != null && result.files.single.path != null) {
                  final authState = context.read<AuthBloc>().state;
                  if (authState is AuthAuthenticated) {
                    context.read<ClassroomBloc>().add(SubmitToAssignment(
                      assignmentId: assignment.id,
                      classroomId: classroomId,
                      studentId: authState.user.id,
                      studentName: authState.user.name,
                      filePath: result.files.single.path!,
                      fileName: result.files.single.name,
                    ));
                  }
                }
              },
            ),
            if (notebooks.isNotEmpty) ...[
              const Divider(color: AppColors.textMuted),
              ...notebooks.take(10).map((nb) => ListTile(
                leading: Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(color: _nbColor(nb).withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
                  child: Center(child: Text(nb.subjectName[0], style: TextStyle(color: _nbColor(nb), fontSize: 16, fontWeight: FontWeight.w800))),
                ),
                title: Text(nb.title, style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w600)),
                subtitle: Text(nb.subjectName, style: TextStyle(color: _nbColor(nb), fontSize: 11)),
                trailing: const Icon(Icons.send_rounded, color: AppColors.kmuGreen, size: 20),
                onTap: () {
                  final authState = context.read<AuthBloc>().state;
                  if (authState is AuthAuthenticated) {
                    context.read<ClassroomBloc>().add(SubmitToAssignment(
                      assignmentId: assignment.id,
                      classroomId: classroomId,
                      studentId: authState.user.id,
                      studentName: authState.user.name,
                      notebookId: nb.id,
                    ));
                  }
                  Navigator.pop(ctx);
                },
              )),
            ],
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Color _nbColor(NotebookEntity nb) {
    switch (nb.subject) {
      case NotebookSubject.anatomy: return AppColors.anatomy;
      case NotebookSubject.physiology: return AppColors.physiology;
      case NotebookSubject.microbiology: return AppColors.microbiology;
    }
  }
}
