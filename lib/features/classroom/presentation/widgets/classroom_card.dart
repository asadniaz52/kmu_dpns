import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../notebook/domain/entities/notebook_entity.dart';
import '../../domain/entities/classroom_entity.dart';
import '../bloc/classroom_bloc.dart';
import '../bloc/classroom_event.dart';

class ClassroomCard extends StatelessWidget {
  final ClassroomEntity classroom;
  final int index;

  const ClassroomCard({super.key, required this.classroom, required this.index});

  Color _subjectColor(NotebookSubject s) {
    switch (s) {
      case NotebookSubject.anatomy: return AppColors.anatomy;
      case NotebookSubject.physiology: return AppColors.physiology;
      case NotebookSubject.microbiology: return AppColors.microbiology;
    }
  }

  @override
  Widget build(BuildContext context) {
    final subjectColor = _subjectColor(classroom.subject);
    
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 400 + index * 60),
      curve: Curves.easeOut,
      builder: (ctx, v, child) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 16 * (1 - v)), child: child)),
      child: GestureDetector(
        onTap: () {
          context.read<ClassroomBloc>().add(SelectClassroom(classroom));
          context.push('/teacher/classrooms/${classroom.id}');
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF30363D)),
          ),
          child: Column(
            children: [
              Container(
                height: 4,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [subjectColor, subjectColor.withOpacity(0.3)]),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 50, height: 50,
                      decoration: BoxDecoration(color: subjectColor.withOpacity(0.12), borderRadius: BorderRadius.circular(14)),
                      child: Icon(Icons.school_rounded, color: subjectColor, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(classroom.name, style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              _chip(classroom.subjectName, subjectColor),
                              const SizedBox(width: 8),
                              const Icon(Icons.people_rounded, color: AppColors.textMuted, size: 14),
                              const SizedBox(width: 4),
                              Text('${classroom.studentCount} students', style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Join code copy
                    GestureDetector(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: classroom.joinCode));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Join code "${classroom.joinCode}" copied!'),
                            backgroundColor: AppColors.info,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.info.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.info.withOpacity(0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.copy_rounded, color: AppColors.info, size: 12),
                            const SizedBox(width: 4),
                            Text(classroom.joinCode, style: const TextStyle(color: AppColors.info, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600)),
    );
  }
}
