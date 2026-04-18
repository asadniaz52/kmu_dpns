import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../notebook/domain/entities/notebook_entity.dart';

class TeacherSubmissionsScreen extends StatelessWidget {
  const TeacherSubmissionsScreen({super.key});

  // Sample data (will come from Firestore in production)
  static final _pending = [
    _Sub(student: 'Hassan Ali', title: 'Heart Anatomy', subject: NotebookSubject.anatomy, submittedAt: DateTime.now().subtract(const Duration(hours: 2))),
    _Sub(student: 'Ayesha Khan', title: 'Gram Staining Practical', subject: NotebookSubject.microbiology, submittedAt: DateTime.now().subtract(const Duration(hours: 5))),
    _Sub(student: 'Umar Bashir', title: 'Blood Pressure Lab', subject: NotebookSubject.physiology, submittedAt: DateTime.now().subtract(const Duration(days: 1))),
    _Sub(student: 'Sara Malik', title: 'Neuron Structure', subject: NotebookSubject.anatomy, submittedAt: DateTime.now().subtract(const Duration(days: 2))),
  ];

  static final _graded = [
    _Sub(student: 'Fatima Noor', title: 'Respiratory System Lab', subject: NotebookSubject.physiology, submittedAt: DateTime.now().subtract(const Duration(days: 5)), grade: 20.0, feedback: 'Excellent work! Very detailed and accurate.'),
    _Sub(student: 'Bilal Shah', title: 'Kidney Cross-Section', subject: NotebookSubject.anatomy, submittedAt: DateTime.now().subtract(const Duration(days: 7)), grade: 16.5, feedback: 'Good effort, improve diagram labels.'),
    _Sub(student: 'Hira Zafar', title: 'Bacterial Culture', subject: NotebookSubject.microbiology, submittedAt: DateTime.now().subtract(const Duration(days: 8)), grade: 18.0, feedback: 'Well-written procedure.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            Expanded(
              child: DefaultTabController(
                length: 2,
                child: Column(
                  children: [
                    const TabBar(
                      indicatorColor: AppColors.kmuGreen,
                      labelColor: AppColors.kmuGreen,
                      unselectedLabelColor: AppColors.textSecondary,
                      labelStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                      tabs: [
                        Tab(text: 'Pending Review'),
                        Tab(text: 'Graded'),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          _buildList(context, _pending, canGrade: true),
                          _buildList(context, _graded, canGrade: false),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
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
            'Review and grade student practicals',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildList(BuildContext context, List<_Sub> subs, {required bool canGrade}) {
    if (subs.isEmpty) {
      return Center(
        child: Text(
          canGrade ? 'No pending submissions.' : 'Nothing graded yet.',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
      );
    }
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
      itemCount: subs.length,
      itemBuilder: (ctx, i) => _TeacherSubCard(sub: subs[i], canGrade: canGrade, index: i),
    );
  }
}

class _TeacherSubCard extends StatelessWidget {
  final _Sub sub;
  final bool canGrade;
  final int index;
  const _TeacherSubCard({required this.sub, required this.canGrade, required this.index});

  Color get subjectColor {
    switch (sub.subject) {
      case NotebookSubject.anatomy: return AppColors.anatomy;
      case NotebookSubject.physiology: return AppColors.physiology;
      case NotebookSubject.microbiology: return AppColors.microbiology;
    }
  }

  String get subjectName {
    switch (sub.subject) {
      case NotebookSubject.anatomy: return 'Anatomy';
      case NotebookSubject.physiology: return 'Physiology';
      case NotebookSubject.microbiology: return 'Microbiology';
    }
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 350 + index * 60),
      curve: Curves.easeOut,
      builder: (ctx, val, child) => Opacity(
        opacity: val,
        child: Transform.translate(offset: Offset(0, 12 * (1 - val)), child: child),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF30363D)),
        ),
        child: Column(
          children: [
            Container(
              height: 3,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [subjectColor, subjectColor.withOpacity(0.2)]),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Student avatar
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [subjectColor.withOpacity(0.6), subjectColor],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            sub.student[0],
                            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(sub.student,
                                style: const TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w700)),
                            Text(sub.title,
                                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: subjectColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(subjectName,
                            style: TextStyle(color: subjectColor, fontSize: 10, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1, color: Color(0xFF30363D)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.access_time_rounded, color: AppColors.textMuted, size: 13),
                      const SizedBox(width: 4),
                      Text(
                        DateFormat('MMM d, h:mm a').format(sub.submittedAt),
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                      ),
                      const Spacer(),
                      if (canGrade)
                        ElevatedButton.icon(
                          onPressed: () => _showGradeDialog(context),
                          icon: const Icon(Icons.rate_review_rounded, size: 14),
                          label: const Text('Grade', style: TextStyle(fontSize: 12)),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        )
                      else
                        _gradeChip(sub.grade!),
                    ],
                  ),
                  if (!canGrade && sub.feedback != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.kmuGold.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.kmuGold.withOpacity(0.2)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.chat_bubble_outline_rounded, color: AppColors.kmuGold, size: 14),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(sub.feedback!,
                                style: const TextStyle(
                                    color: AppColors.textSecondary, fontSize: 12, fontStyle: FontStyle.italic)),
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
      ),
    );
  }

  Widget _gradeChip(double grade) {
    final pct = (grade / 20 * 100).round();
    final color = pct >= 80 ? AppColors.success : pct >= 60 ? AppColors.kmuGold : AppColors.error;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text('${grade.toStringAsFixed(1)} / 20',
          style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w800)),
    );
  }

  void _showGradeDialog(BuildContext context) {
    double selectedGrade = 15.0;
    final feedbackCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          backgroundColor: AppColors.bgCard,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Grade Practical', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
              Text('${sub.student} — ${sub.title}',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${selectedGrade.toStringAsFixed(1)} / 20',
                  style: const TextStyle(color: AppColors.kmuGold, fontSize: 28, fontWeight: FontWeight.w800)),
              Slider(
                value: selectedGrade,
                min: 0,
                max: 20,
                divisions: 40,
                activeColor: AppColors.kmuGold,
                inactiveColor: AppColors.textMuted,
                onChanged: (v) => setState(() => selectedGrade = v),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: feedbackCtrl,
                maxLines: 3,
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                decoration: const InputDecoration(
                  hintText: 'Write feedback for the student...',
                  labelText: 'Feedback',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text('${sub.student} graded: ${selectedGrade.toStringAsFixed(1)}/20'),
                  backgroundColor: AppColors.kmuGreen,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  margin: const EdgeInsets.all(16),
                ));
              },
              child: const Text('Submit Grade'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Sub {
  final String student;
  final String title;
  final NotebookSubject subject;
  final DateTime submittedAt;
  final double? grade;
  final String? feedback;

  const _Sub({
    required this.student,
    required this.title,
    required this.subject,
    required this.submittedAt,
    this.grade,
    this.feedback,
  });
}
