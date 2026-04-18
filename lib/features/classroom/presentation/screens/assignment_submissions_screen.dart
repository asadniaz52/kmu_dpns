import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/assignment_entity.dart';
import '../bloc/classroom_bloc.dart';
import '../bloc/classroom_event.dart';
import '../bloc/classroom_state.dart';

class AssignmentSubmissionsScreen extends StatelessWidget {
  final String assignmentId;
  const AssignmentSubmissionsScreen({super.key, required this.assignmentId});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ClassroomBloc, ClassroomState>(
      listener: (context, state) {
        if (state is ClassroomLoaded && state.successMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.successMessage!), backgroundColor: AppColors.kmuGreen, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          );
        }
      },
      builder: (context, state) {
        final submissions = state is ClassroomLoaded ? state.submissions : <SubmissionEntity>[];
        final assignment = state is ClassroomLoaded
            ? state.assignments.cast<AssignmentEntity?>().firstWhere((a) => a?.id == assignmentId, orElse: () => null)
            : null;

        return Scaffold(
          backgroundColor: AppColors.bgDark,
          appBar: AppBar(
            backgroundColor: AppColors.bgSurface,
            leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary, size: 20), onPressed: () => context.pop()),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(assignment?.title ?? 'Submissions', style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w700)),
                Text('${submissions.length} submissions', style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
              ],
            ),
          ),
          body: submissions.isEmpty
              ? const Center(child: Text('No submissions yet.', style: TextStyle(color: AppColors.textSecondary, fontSize: 15)))
              : ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                  itemCount: submissions.length,
                  itemBuilder: (ctx, i) => _SubmissionTile(submission: submissions[i]),
                ),
        );
      },
    );
  }
}

class _SubmissionTile extends StatelessWidget {
  final SubmissionEntity submission;
  const _SubmissionTile({required this.submission});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF30363D)),
      ),
      child: Row(
        children: [
          Container(
            width: 46, height: 46,
            decoration: BoxDecoration(color: (submission.isGraded ? AppColors.kmuGold : AppColors.info).withOpacity(0.12), shape: BoxShape.circle),
            child: Center(child: Text(submission.studentName.isNotEmpty ? submission.studentName[0] : 'S', style: TextStyle(color: submission.isGraded ? AppColors.kmuGold : AppColors.info, fontSize: 18, fontWeight: FontWeight.w800))),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(submission.studentName, style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text('Submitted ${DateFormat('MMM d, h:mm a').format(submission.submittedAt)}', style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                if (submission.isGraded) ...[
                  const SizedBox(height: 4),
                  Text('Grade: ${submission.grade!.toStringAsFixed(1)}/20', style: const TextStyle(color: AppColors.kmuGold, fontSize: 12, fontWeight: FontWeight.w700)),
                ],
              ],
            ),
          ),
          if (!submission.isGraded)
            ElevatedButton(
              onPressed: () => _showGradeDialog(context, submission),
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8), minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
              child: const Text('Grade', style: TextStyle(fontSize: 12)),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: AppColors.kmuGold.withOpacity(0.12), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.kmuGold.withOpacity(0.3))),
              child: Text('${submission.grade!.toStringAsFixed(1)}/20', style: const TextStyle(color: AppColors.kmuGold, fontSize: 13, fontWeight: FontWeight.w800)),
            ),
        ],
      ),
    );
  }

  void _showGradeDialog(BuildContext context, SubmissionEntity sub) {
    final gradeCtrl = TextEditingController();
    final feedbackCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Grade ${sub.studentName}', style: const TextStyle(color: AppColors.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: gradeCtrl, style: const TextStyle(color: AppColors.textPrimary), keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Grade (0–20)', prefixIcon: Icon(Icons.star_rounded))),
            const SizedBox(height: 12),
            TextField(controller: feedbackCtrl, style: const TextStyle(color: AppColors.textPrimary), maxLines: 3, decoration: const InputDecoration(hintText: 'Feedback (optional)', prefixIcon: Padding(padding: EdgeInsets.only(bottom: 48), child: Icon(Icons.comment_rounded)))),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final grade = double.tryParse(gradeCtrl.text.trim());
              if (grade == null || grade < 0 || grade > 20) return;
              context.read<ClassroomBloc>().add(GradeSubmission(
                submissionId: sub.id,
                grade: grade,
                feedback: feedbackCtrl.text.trim().isNotEmpty ? feedbackCtrl.text.trim() : 'Good work!',
              ));
              Navigator.pop(ctx);
            },
            child: const Text('Submit Grade'),
          ),
        ],
      ),
    );
  }
}
