import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../notebook/domain/entities/notebook_entity.dart';
import '../../domain/entities/classroom_entity.dart';
import '../bloc/classroom_bloc.dart';
import '../bloc/classroom_event.dart';
import '../bloc/classroom_state.dart';

class TeacherClassroomsScreen extends StatefulWidget {
  const TeacherClassroomsScreen({super.key});

  @override
  State<TeacherClassroomsScreen> createState() => _TeacherClassroomsScreenState();
}

class _TeacherClassroomsScreenState extends State<TeacherClassroomsScreen> {
  @override
  void initState() {
    super.initState();
    _loadClassrooms();
  }

  void _loadClassrooms() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context.read<ClassroomBloc>().add(LoadTeacherClassrooms(authState.user.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: BlocConsumer<ClassroomBloc, ClassroomState>(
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
            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _buildHeader(context)),
                if (state is ClassroomLoading)
                  const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator(color: AppColors.kmuGreen)),
                  )
                else if (state is ClassroomLoaded) ...[
                  if (state.classrooms.isEmpty)
                    SliverFillRemaining(child: _buildEmpty())
                  else
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (ctx, i) => _ClassroomCard(
                          classroom: state.classrooms[i],
                          index: i,
                        ),
                        childCount: state.classrooms.length,
                      ),
                    ),
                ],
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateDialog(context),
        backgroundColor: AppColors.kmuGreen,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('New Classroom', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('My Classrooms', style: TextStyle(color: AppColors.textPrimary, fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
          SizedBox(height: 4),
          Text('Manage your classes and assignments', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(color: AppColors.bgCard, shape: BoxShape.circle, border: Border.all(color: const Color(0xFF30363D))),
            child: const Icon(Icons.school_outlined, color: AppColors.textMuted, size: 36),
          ),
          const SizedBox(height: 20),
          const Text('No classrooms yet', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          const Text('Create your first classroom to get started.', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
        ],
      ),
    );
  }

  void _showCreateDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    NotebookSubject selectedSubject = NotebookSubject.anatomy;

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
              const Text('Create Classroom', style: TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 20),
              TextField(
                controller: nameCtrl,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(hintText: 'e.g. Anatomy Section-A', prefixIcon: Icon(Icons.class_rounded)),
              ),
              const SizedBox(height: 16),
              const Text('Subject', style: TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              Row(
                children: NotebookSubject.values.map((s) {
                  final isSelected = s == selectedSubject;
                  final color = _subjectColor(s);
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setSheetState(() => selectedSubject = s),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected ? color.withOpacity(0.15) : AppColors.bgDark,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: isSelected ? color : const Color(0xFF30363D), width: isSelected ? 2 : 1),
                        ),
                        child: Center(
                          child: Text(
                            _subjectLabel(s),
                            style: TextStyle(color: isSelected ? color : AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    if (nameCtrl.text.trim().isEmpty) return;
                    final authState = context.read<AuthBloc>().state;
                    if (authState is AuthAuthenticated) {
                      context.read<ClassroomBloc>().add(CreateClassroom(
                        name: nameCtrl.text.trim(),
                        subject: selectedSubject,
                        teacherId: authState.user.id,
                        teacherName: authState.user.name,
                      ));
                    }
                    Navigator.pop(ctx);
                  },
                  child: const Text('Create Classroom', style: TextStyle(fontSize: 15)),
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

  String _subjectLabel(NotebookSubject s) {
    switch (s) {
      case NotebookSubject.anatomy: return 'Anatomy';
      case NotebookSubject.physiology: return 'Physiology';
      case NotebookSubject.microbiology: return 'Microbiology';
    }
  }
}

class _ClassroomCard extends StatelessWidget {
  final ClassroomEntity classroom;
  final int index;

  const _ClassroomCard({required this.classroom, required this.index});

  Color get subjectColor {
    switch (classroom.subject) {
      case NotebookSubject.anatomy: return AppColors.anatomy;
      case NotebookSubject.physiology: return AppColors.physiology;
      case NotebookSubject.microbiology: return AppColors.microbiology;
    }
  }

  @override
  Widget build(BuildContext context) {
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
                              Icon(Icons.people_rounded, color: AppColors.textMuted, size: 14),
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
