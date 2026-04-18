import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../bloc/notebook_bloc.dart';
import '../bloc/notebook_event.dart';
import '../bloc/notebook_state.dart';
import '../../domain/entities/notebook_entity.dart';

class NewNotebookScreen extends StatefulWidget {
  const NewNotebookScreen({super.key});

  @override
  State<NewNotebookScreen> createState() => _NewNotebookScreenState();
}

class _NewNotebookScreenState extends State<NewNotebookScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  NotebookSubject _selectedSubject = NotebookSubject.anatomy;
  late AnimationController _animController;
  late Animation<double> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _slideAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final authState = context.read<AuthBloc>().state;
      final ownerId = authState is AuthAuthenticated ? authState.user.id : '';
      context.read<NotebookBloc>().add(NotebookCreateRequested(
            ownerId: ownerId,
            title: _titleController.text.trim(),
            subject: _selectedSubject,
            description: _descriptionController.text.trim().isNotEmpty
                ? _descriptionController.text.trim()
                : null,
          ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<NotebookBloc, NotebookState>(
      listener: (context, state) {
        if (state is NotebooksLoaded && state.selectedNotebook != null) {
          context.go('/student/notebooks/editor');
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.bgDark,
        appBar: AppBar(
          backgroundColor: AppColors.bgDark,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                color: AppColors.textPrimary, size: 20),
            onPressed: () => context.pop(),
          ),
          title: const Text(
            'New Practical',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          elevation: 0,
        ),
        body: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.05),
            end: Offset.zero,
          ).animate(_slideAnim),
          child: FadeTransition(
            opacity: _slideAnim,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _SectionLabel('Practical Title'),
                    const SizedBox(height: 8),
                    TextFormField(
                      key: const Key('notebook_title'),
                      controller: _titleController,
                      style: const TextStyle(color: AppColors.textPrimary),
                      decoration: const InputDecoration(
                        hintText: 'e.g. Heart Anatomy — Practical 1',
                        prefixIcon: Icon(Icons.title_rounded),
                      ),
                      validator: (v) =>
                          (v == null || v.isEmpty) ? 'Title is required' : null,
                    ),
                    const SizedBox(height: 24),
                    const _SectionLabel('Subject'),
                    const SizedBox(height: 10),
                    _SubjectSelector(
                      selected: _selectedSubject,
                      onChanged: (s) => setState(() => _selectedSubject = s),
                    ),
                    const SizedBox(height: 24),
                    const _SectionLabel('Description (optional)'),
                    const SizedBox(height: 8),
                    TextFormField(
                      key: const Key('notebook_description'),
                      controller: _descriptionController,
                      style: const TextStyle(color: AppColors.textPrimary),
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Brief description of this practical...',
                        prefixIcon: Padding(
                          padding: EdgeInsets.only(bottom: 48),
                          child: Icon(Icons.description_outlined),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                    BlocBuilder<NotebookBloc, NotebookState>(
                      builder: (context, state) {
                        final isLoading = state is NotebookCreating;
                        return SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton.icon(
                            key: const Key('create_notebook_button'),
                            onPressed: isLoading ? null : _submit,
                            icon: isLoading
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.add_rounded),
                            label: Text(
                              isLoading ? 'Creating...' : 'Create Notebook',
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
      ),
    );
  }
}

class _SubjectSelector extends StatelessWidget {
  final NotebookSubject selected;
  final ValueChanged<NotebookSubject> onChanged;

  const _SubjectSelector({
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: NotebookSubject.values.map((s) {
        final isSelected = s == selected;
        final color = _color(s);
        return Expanded(
          child: GestureDetector(
            onTap: () => onChanged(s),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: isSelected ? color.withOpacity(0.15) : AppColors.bgCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected ? color : const Color(0xFF30363D),
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    _icon(s),
                    color: isSelected ? color : AppColors.textSecondary,
                    size: 22,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _label(s),
                    style: TextStyle(
                      color: isSelected ? color : AppColors.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Color _color(NotebookSubject s) {
    switch (s) {
      case NotebookSubject.anatomy: return AppColors.anatomy;
      case NotebookSubject.physiology: return AppColors.physiology;
      case NotebookSubject.microbiology: return AppColors.microbiology;
    }
  }

  IconData _icon(NotebookSubject s) {
    switch (s) {
      case NotebookSubject.anatomy: return Icons.favorite_rounded;
      case NotebookSubject.physiology: return Icons.water_drop_rounded;
      case NotebookSubject.microbiology: return Icons.biotech_rounded;
    }
  }

  String _label(NotebookSubject s) {
    switch (s) {
      case NotebookSubject.anatomy: return 'Anatomy';
      case NotebookSubject.physiology: return 'Physiology';
      case NotebookSubject.microbiology: return 'Microbiology';
    }
  }
}
