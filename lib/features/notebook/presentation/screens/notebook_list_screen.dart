import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../bloc/notebook_bloc.dart';
import '../bloc/notebook_event.dart';
import '../bloc/notebook_state.dart';
import '../../domain/entities/notebook_entity.dart';

class NotebookListScreen extends StatefulWidget {
  const NotebookListScreen({super.key});

  @override
  State<NotebookListScreen> createState() => _NotebookListScreenState();
}

class _NotebookListScreenState extends State<NotebookListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final subjects = [null, NotebookSubject.anatomy, NotebookSubject.physiology, NotebookSubject.microbiology];
  final tabLabels = ['All', 'Anatomy', 'Physiology', 'Microbiology'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        context.read<NotebookBloc>().add(
              NotebookFilterChanged(subjects[_tabController.index]),
            );
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            _buildTabs(),
            Expanded(child: _buildBody(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'My Notebooks',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'All your practical notebooks',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const Spacer(),
          _sortButton(context),
        ],
      ),
    );
  }

  Widget _sortButton(BuildContext context) {
    return BlocBuilder<NotebookBloc, NotebookState>(
      builder: (context, state) {
        final sort = state is NotebooksLoaded ? state.activeSort : NotebookSort.newest;
        return PopupMenuButton<NotebookSort>(
          icon: const Icon(Icons.sort_rounded, color: AppColors.textSecondary),
          color: AppColors.bgCard,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          initialValue: sort,
          onSelected: (s) =>
              context.read<NotebookBloc>().add(NotebookSortChanged(s)),
          itemBuilder: (ctx) => [
            _sortItem(NotebookSort.newest, 'Newest First', sort),
            _sortItem(NotebookSort.oldest, 'Oldest First', sort),
            _sortItem(NotebookSort.alphabetical, 'A–Z', sort),
          ],
        );
      },
    );
  }

  PopupMenuItem<NotebookSort> _sortItem(
      NotebookSort value, String label, NotebookSort current) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(
            value == current ? Icons.radio_button_checked : Icons.radio_button_off,
            color: value == current ? AppColors.kmuGreen : AppColors.textSecondary,
            size: 16,
          ),
          const SizedBox(width: 10),
          Text(label,
              style: TextStyle(
                  color: value == current
                      ? AppColors.textPrimary
                      : AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        dividerColor: Colors.transparent,
        indicatorColor: AppColors.kmuGreen,
        indicatorWeight: 2,
        labelColor: AppColors.kmuGreen,
        unselectedLabelColor: AppColors.textSecondary,
        labelStyle:
            const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        unselectedLabelStyle:
            const TextStyle(fontWeight: FontWeight.w400, fontSize: 13),
        tabs: tabLabels.map((t) => Tab(text: t)).toList(),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    return BlocBuilder<NotebookBloc, NotebookState>(
      builder: (context, state) {
        if (state is NotebookLoading || state is NotebookCreating) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.kmuGreen),
          );
        }
        if (state is NotebooksLoaded) {
          final notebooks = state.filteredNotebooks;
          if (notebooks.isEmpty) {
            return _buildEmpty(context);
          }
          return ListView.builder(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            itemCount: notebooks.length,
            itemBuilder: (ctx, idx) =>
                _NotebookCard(notebook: notebooks[idx], index: idx),
          );
        }
        if (state is NotebookError) {
          return Center(
            child: Text(state.message,
                style: const TextStyle(color: AppColors.error)),
          );
        }
        return const SizedBox();
      },
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF30363D)),
              ),
              child: const Icon(Icons.book_outlined,
                  color: AppColors.textMuted, size: 36),
            ),
            const SizedBox(height: 20),
            const Text(
              'No notebooks here',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tap the + button to create your first practical notebook.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _NotebookCard extends StatelessWidget {
  final NotebookEntity notebook;
  final int index;

  const _NotebookCard({required this.notebook, required this.index});

  Color get subjectColor {
    switch (notebook.subject) {
      case NotebookSubject.anatomy: return AppColors.anatomy;
      case NotebookSubject.physiology: return AppColors.physiology;
      case NotebookSubject.microbiology: return AppColors.microbiology;
    }
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 400 + index * 60),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 16 * (1 - value)),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: GestureDetector(
        onTap: () {
          context.read<NotebookBloc>().add(NotebookSelected(notebook));
          context.push('/student/notebooks/editor');
        },
        onLongPress: () => _showOptions(context),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF30363D)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.25),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Colored top bar
              Container(
                height: 4,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [subjectColor, subjectColor.withOpacity(0.3)],
                  ),
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(18)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: subjectColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: subjectColor.withOpacity(0.3)),
                          ),
                          child: Center(
                            child: Text(
                              notebook.subjectName[0],
                              style: TextStyle(
                                color: subjectColor,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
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
                                  fontWeight: FontWeight.w700,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                notebook.subjectName,
                                style: TextStyle(
                                  color: subjectColor,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => _showOptions(context),
                          icon: const Icon(Icons.more_vert,
                              color: AppColors.textSecondary, size: 20),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                    if (notebook.description != null &&
                        notebook.description!.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        notebook.description!,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        _statusChip(notebook),
                        const Spacer(),
                        if (notebook.isGraded && notebook.grade != null)
                          _gradeChip(notebook.grade!),
                        const SizedBox(width: 8),
                        Text(
                          DateFormat('MMM d, yy').format(notebook.updatedAt),
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                          ),
                        ),
                      ],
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

  Widget _statusChip(NotebookEntity nb) {
    Color color;
    IconData icon;
    switch (nb.status) {
      case NotebookStatus.draft:
        color = AppColors.textSecondary;
        icon = Icons.edit_outlined;
        break;
      case NotebookStatus.submitted:
        color = AppColors.info;
        icon = Icons.upload_outlined;
        break;
      case NotebookStatus.graded:
        color = AppColors.kmuGold;
        icon = Icons.star_rounded;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 11),
          const SizedBox(width: 4),
          Text(
            nb.statusLabel,
            style:
                TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _gradeChip(double grade) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.kmuGold.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.kmuGold.withOpacity(0.3)),
      ),
      child: Text(
        '${grade.toStringAsFixed(1)}/20',
        style: const TextStyle(
          color: AppColors.kmuGold,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  void _showOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.textMuted,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.edit_outlined, color: AppColors.kmuGreen),
              title: const Text('Edit', style: TextStyle(color: AppColors.textPrimary)),
              onTap: () {
                Navigator.pop(ctx);
                context.read<NotebookBloc>().add(NotebookSelected(notebook));
                context.push('/student/notebooks/editor');
              },
            ),
            if (notebook.isDraft)
              ListTile(
                leading: const Icon(Icons.upload_outlined, color: AppColors.info),
                title: const Text('Submit to Teacher',
                    style: TextStyle(color: AppColors.textPrimary)),
                onTap: () => Navigator.pop(ctx),
              ),
            ListTile(
              leading: const Icon(Icons.delete_outlined, color: AppColors.error),
              title: const Text('Delete',
                  style: TextStyle(color: AppColors.error)),
              onTap: () {
                Navigator.pop(ctx);
                context.read<NotebookBloc>().add(NotebookDeleteRequested(notebook.id));
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
