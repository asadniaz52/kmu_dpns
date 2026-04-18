import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../notebook/presentation/bloc/notebook_bloc.dart';
import '../../../notebook/presentation/bloc/notebook_state.dart';
import '../../../notebook/domain/entities/notebook_entity.dart';

class SubmissionsScreen extends StatelessWidget {
  const SubmissionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            Expanded(child: _buildBody(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Submissions',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Track the status of your submitted practicals',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    return BlocBuilder<NotebookBloc, NotebookState>(
      builder: (context, state) {
        if (state is NotebookLoading) {
          return const Center(
              child: CircularProgressIndicator(color: AppColors.kmuGreen));
        }
        if (state is NotebooksLoaded) {
          final submitted = state.allNotebooks
              .where((n) =>
                  n.status == NotebookStatus.submitted ||
                  n.status == NotebookStatus.graded)
              .toList();

          if (submitted.isEmpty) {
            return _buildEmpty(context);
          }

          return DefaultTabController(
            length: 2,
            child: Column(
              children: [
                const TabBar(
                  indicatorColor: AppColors.kmuGreen,
                  labelColor: AppColors.kmuGreen,
                  unselectedLabelColor: AppColors.textSecondary,
                  labelStyle:
                      TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  tabs: [
                    Tab(text: 'Pending Review'),
                    Tab(text: 'Graded'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _SubmissionList(
                        notebooks: submitted
                            .where((n) => n.status == NotebookStatus.submitted)
                            .toList(),
                      ),
                      _SubmissionList(
                        notebooks: submitted
                            .where((n) => n.status == NotebookStatus.graded)
                            .toList(),
                        showGrades: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }
        return const SizedBox();
      },
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF30363D)),
              ),
              child: const Icon(Icons.upload_file_outlined,
                  color: AppColors.textMuted, size: 40),
            ),
            const SizedBox(height: 20),
            const Text(
              'No submissions yet',
              style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              'Submit a practical from your notebooks to see it here.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _SubmissionList extends StatelessWidget {
  final List<NotebookEntity> notebooks;
  final bool showGrades;

  const _SubmissionList({required this.notebooks, this.showGrades = false});

  @override
  Widget build(BuildContext context) {
    if (notebooks.isEmpty) {
      return Center(
        child: Text(
          showGrades ? 'No graded practicals yet.' : 'No pending submissions.',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      );
    }
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
      itemCount: notebooks.length,
      itemBuilder: (ctx, i) =>
          _SubmissionCard(notebook: notebooks[i], showGrade: showGrades),
    );
  }
}

class _SubmissionCard extends StatelessWidget {
  final NotebookEntity notebook;
  final bool showGrade;
  const _SubmissionCard({required this.notebook, this.showGrade = false});

  Color get subjectColor {
    switch (notebook.subject) {
      case NotebookSubject.anatomy:
        return AppColors.anatomy;
      case NotebookSubject.physiology:
        return AppColors.physiology;
      case NotebookSubject.microbiology:
        return AppColors.microbiology;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF30363D)),
      ),
      child: Column(
        children: [
          // Colored top accent
          Container(
            height: 3,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [subjectColor, subjectColor.withOpacity(0.2)],
              ),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: subjectColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: subjectColor.withOpacity(0.25)),
                      ),
                      child: Center(
                        child: Text(
                          notebook.subjectName[0],
                          style: TextStyle(
                              color: subjectColor,
                              fontSize: 18,
                              fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            notebook.title,
                            style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            notebook.subjectName,
                            style: TextStyle(
                                color: subjectColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(height: 1, color: Color(0xFF30363D)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _infoChip(
                      Icons.access_time_rounded,
                      'Submitted ${DateFormat('MMM d').format(notebook.updatedAt)}',
                      AppColors.textSecondary,
                    ),
                    const Spacer(),
                    if (showGrade && notebook.grade != null)
                      _gradeDisplay(notebook.grade!)
                    else
                      _statusChip(),
                  ],
                ),
                if (showGrade && notebook.feedback != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.kmuGold.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: AppColors.kmuGold.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.format_quote_rounded,
                            color: AppColors.kmuGold, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            notebook.feedback!,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoChip(IconData icon, String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 13),
        const SizedBox(width: 5),
        Text(label,
            style: TextStyle(
                color: color, fontSize: 12, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _statusChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.info.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.info.withOpacity(0.3)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.hourglass_top_rounded, color: AppColors.info, size: 12),
          SizedBox(width: 5),
          Text('Awaiting Review',
              style: TextStyle(
                  color: AppColors.info,
                  fontSize: 11,
                  fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _gradeDisplay(double grade) {
    final pct = (grade / 20 * 100).round();
    final color = pct >= 80
        ? AppColors.success
        : pct >= 60
            ? AppColors.kmuGold
            : AppColors.error;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, color: color, size: 14),
          const SizedBox(width: 5),
          Text(
            '${grade.toStringAsFixed(1)} / 20',
            style: TextStyle(
                color: color, fontSize: 13, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
