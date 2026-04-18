import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../classroom/presentation/bloc/classroom_bloc.dart';
import '../../../classroom/presentation/bloc/classroom_event.dart';
import '../../../classroom/presentation/bloc/classroom_state.dart';
import '../../../classroom/presentation/widgets/classroom_card.dart';

class TeacherDashboardScreen extends StatefulWidget {
  const TeacherDashboardScreen({super.key});

  @override
  State<TeacherDashboardScreen> createState() => _TeacherDashboardScreenState();
}

class _TeacherDashboardScreenState extends State<TeacherDashboardScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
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
                SnackBar(content: Text(state.successMessage!), backgroundColor: AppColors.kmuGreen, behavior: SnackBarBehavior.floating),
              );
            }
          },
          builder: (context, state) {
            return RefreshIndicator(
              onRefresh: () async => _loadData(),
              color: AppColors.kmuGreen,
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(child: _buildWelcome(context)),
                  SliverToBoxAdapter(child: _buildStatRow(state)),
                  SliverToBoxAdapter(child: _buildSectionLabel('My Classrooms')),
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
                          (ctx, i) => ClassroomCard(
                            classroom: state.classrooms[i],
                            index: i,
                          ),
                          childCount: state.classrooms.length,
                        ),
                      ),
                  ] else ...[
                    const SliverFillRemaining(
                      child: Center(child: Text('Something went wrong', style: TextStyle(color: AppColors.textSecondary))),
                    )
                  ],
                  const SliverToBoxAdapter(child: SizedBox(height: 100)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildWelcome(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Faculty Portal',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Dashboard',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(ClassroomState state) {
    final classCount = state is ClassroomLoaded ? state.classrooms.length : 0;
    int totalStudents = 0;
    if (state is ClassroomLoaded) {
      for (var c in state.classrooms) {
        totalStudents += c.studentCount;
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _statCard(classCount.toString(), 'Active Classes', Icons.school_rounded, AppColors.kmuGreen),
          const SizedBox(width: 10),
          _statCard(totalStudents.toString(), 'Students', Icons.people_rounded, AppColors.info),
          const SizedBox(width: 10),
          _statCard('94%', 'Engagement', Icons.trending_up_rounded, AppColors.kmuGold),
        ],
      ),
    );
  }

  Widget _statCard(String val, String label, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.1)),
        ),
        child: Column(
          children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(height: 10),
            Text(val, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.w800)),
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 10, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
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
          const Text('No classrooms found', style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          const Text('Tap the + button to create a class', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        ],
      ),
    );
  }
}
