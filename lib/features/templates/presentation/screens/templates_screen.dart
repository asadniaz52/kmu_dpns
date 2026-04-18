import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../notebook/presentation/bloc/notebook_bloc.dart';
import '../../../notebook/presentation/bloc/notebook_event.dart';
import '../../../notebook/domain/entities/notebook_entity.dart';

class TemplatesScreen extends StatelessWidget {
  const TemplatesScreen({super.key});

  static const _templates = [
    // ────────────── ANATOMY (10) ──────────────
    _Template(
      id: 'heart_anatomy',
      title: 'Heart Anatomy',
      description: 'Internal chambers, valves, and major vessels',
      subject: NotebookSubject.anatomy,
      sections: ['Aim', 'Diagram Space', 'Labeling', 'Procedure', 'Viva Qs'],
    ),
    _Template(
      id: 'neuron_structure',
      title: 'Neuron Structure',
      description: 'Motor and sensory neuron anatomy with myelin sheath',
      subject: NotebookSubject.anatomy,
      sections: ['Aim', 'Diagram Space', 'Labeling', 'Observation', 'Viva Qs'],
    ),
    _Template(
      id: 'kidney_anatomy',
      title: 'Kidney Cross-Section',
      description: 'Cortex, medulla, nephron structure and blood supply',
      subject: NotebookSubject.anatomy,
      sections: ['Aim', 'Diagram Space', 'Observation Table', 'Conclusion'],
    ),
    _Template(
      id: 'brain_anatomy',
      title: 'Brain Anatomy',
      description: 'Cerebrum, cerebellum, brainstem regions and ventricles',
      subject: NotebookSubject.anatomy,
      sections: ['Aim', 'Diagram Space', 'Labeling', 'Clinical Significance', 'Viva Qs'],
    ),
    _Template(
      id: 'lung_anatomy',
      title: 'Lung Anatomy',
      description: 'Lobes, bronchial tree, alveolar structure and pleura',
      subject: NotebookSubject.anatomy,
      sections: ['Aim', 'Diagram Space', 'Labeling', 'Observation', 'Conclusion'],
    ),
    _Template(
      id: 'eye_structure',
      title: 'Eye Structure',
      description: 'Cornea, lens, retina, optic disc and aqueous humor',
      subject: NotebookSubject.anatomy,
      sections: ['Aim', 'Diagram Space', 'Labeling', 'Procedure', 'Viva Qs'],
    ),
    _Template(
      id: 'ear_anatomy',
      title: 'Ear Anatomy',
      description: 'External, middle, and inner ear structures with cochlea',
      subject: NotebookSubject.anatomy,
      sections: ['Aim', 'Diagram Space', 'Labeling', 'Observation', 'Conclusion'],
    ),
    _Template(
      id: 'digestive_tract',
      title: 'Digestive Tract',
      description: 'Esophagus to rectum, histological layers and glands',
      subject: NotebookSubject.anatomy,
      sections: ['Aim', 'Diagram Space', 'Histology Table', 'Discussion', 'Viva Qs'],
    ),
    _Template(
      id: 'skeletal_muscles',
      title: 'Skeletal Muscles',
      description: 'Origin, insertion and action of major muscle groups',
      subject: NotebookSubject.anatomy,
      sections: ['Aim', 'Diagram Space', 'Muscle Table', 'Procedure', 'Conclusion'],
    ),
    _Template(
      id: 'liver_anatomy',
      title: 'Liver Anatomy',
      description: 'Lobes, hepatic lobule, portal triad, and bile duct system',
      subject: NotebookSubject.anatomy,
      sections: ['Aim', 'Diagram Space', 'Labeling', 'Observation', 'Viva Qs'],
    ),
    // ────────────── PHYSIOLOGY (10) ──────────────
    _Template(
      id: 'blood_pressure',
      title: 'Blood Pressure Lab',
      description: 'Measurement techniques, normal ranges, and factors',
      subject: NotebookSubject.physiology,
      sections: ['Aim', 'Apparatus', 'Procedure', 'Results Table', 'Conclusion'],
    ),
    _Template(
      id: 'spirometry',
      title: 'Spirometry & Lung Volumes',
      description: 'TV, ERV, IRV, FRC, TLC measurements',
      subject: NotebookSubject.physiology,
      sections: ['Aim', 'Procedure', 'Observation Table', 'Graph', 'Discussion'],
    ),
    _Template(
      id: 'ecg_recording',
      title: 'ECG Recording',
      description: 'Lead placement, P-QRS-T wave analysis and intervals',
      subject: NotebookSubject.physiology,
      sections: ['Aim', 'Apparatus', 'Procedure', 'ECG Tracing', 'Interpretation', 'Conclusion'],
    ),
    _Template(
      id: 'nerve_conduction',
      title: 'Nerve Impulse Conduction',
      description: 'Action potential, refractory period and conduction velocity',
      subject: NotebookSubject.physiology,
      sections: ['Aim', 'Theory', 'Procedure', 'Observation', 'Discussion'],
    ),
    _Template(
      id: 'bmr_calculation',
      title: 'BMR Calculation',
      description: 'Basal metabolic rate estimation using Harris-Benedict equation',
      subject: NotebookSubject.physiology,
      sections: ['Aim', 'Formula', 'Data Collection', 'Calculation', 'Conclusion'],
    ),
    _Template(
      id: 'muscle_contraction',
      title: 'Muscle Contraction',
      description: 'Isotonic vs isometric contraction, tetanus and fatigue',
      subject: NotebookSubject.physiology,
      sections: ['Aim', 'Apparatus', 'Procedure', 'Myogram', 'Discussion'],
    ),
    _Template(
      id: 'osmosis_experiment',
      title: 'Osmosis Experiment',
      description: 'Effect of hypo-, iso- and hypertonic solutions on RBCs',
      subject: NotebookSubject.physiology,
      sections: ['Aim', 'Materials', 'Procedure', 'Observation Table', 'Conclusion'],
    ),
    _Template(
      id: 'reflex_arc',
      title: 'Reflex Arc',
      description: 'Knee jerk, pupillary light reflex and plantar reflex testing',
      subject: NotebookSubject.physiology,
      sections: ['Aim', 'Theory', 'Procedure', 'Results Table', 'Discussion'],
    ),
    _Template(
      id: 'blood_typing',
      title: 'Blood Typing',
      description: 'ABO grouping and Rh factor determination with antisera',
      subject: NotebookSubject.physiology,
      sections: ['Aim', 'Materials', 'Procedure', 'Observation', 'Conclusion'],
    ),
    _Template(
      id: 'hemoglobin_estimation',
      title: 'Hemoglobin Estimation',
      description: 'Sahli hemoglobinometer method for Hb concentration',
      subject: NotebookSubject.physiology,
      sections: ['Aim', 'Apparatus', 'Procedure', 'Reading', 'Conclusion'],
    ),
    // ────────────── MICROBIOLOGY (10) ──────────────
    _Template(
      id: 'gram_staining',
      title: 'Gram Staining',
      description: 'Bacterial cell wall differentiation with Gram stain',
      subject: NotebookSubject.microbiology,
      sections: ['Aim', 'Materials', 'Procedure', 'Observation', 'Conclusion'],
    ),
    _Template(
      id: 'bacterial_culture',
      title: 'Bacterial Culture',
      description: 'Isolation, culturing, and colony identification',
      subject: NotebookSubject.microbiology,
      sections: ['Aim', 'Media Preparation', 'Procedure', 'Colony Morphology'],
    ),
    _Template(
      id: 'microscopy_basics',
      title: 'Microscopy Basics',
      description: 'Light microscope parts, oil immersion, and specimen prep',
      subject: NotebookSubject.microbiology,
      sections: ['Aim', 'Parts Diagram', 'Procedure', 'Observation', 'Viva Qs'],
    ),
    _Template(
      id: 'antibiotic_sensitivity',
      title: 'Antibiotic Sensitivity',
      description: 'Kirby-Bauer disk diffusion method for AST',
      subject: NotebookSubject.microbiology,
      sections: ['Aim', 'Materials', 'Procedure', 'Zone Measurement', 'Interpretation'],
    ),
    _Template(
      id: 'fungal_identification',
      title: 'Fungal Identification',
      description: 'KOH mount, LPCB staining for common fungi',
      subject: NotebookSubject.microbiology,
      sections: ['Aim', 'Materials', 'Procedure', 'Observation', 'Conclusion'],
    ),
    _Template(
      id: 'sterilization_methods',
      title: 'Sterilization Methods',
      description: 'Autoclaving, hot air oven, chemical and filtration methods',
      subject: NotebookSubject.microbiology,
      sections: ['Aim', 'Methods Table', 'Procedure', 'Observation', 'Conclusion'],
    ),
    _Template(
      id: 'biochemical_tests',
      title: 'Biochemical Tests',
      description: 'IMViC, catalase, oxidase, coagulase and urease tests',
      subject: NotebookSubject.microbiology,
      sections: ['Aim', 'Materials', 'Procedure', 'Results Table', 'Identification'],
    ),
    _Template(
      id: 'colony_morphology',
      title: 'Colony Morphology',
      description: 'Size, shape, color, margin, elevation on culture plates',
      subject: NotebookSubject.microbiology,
      sections: ['Aim', 'Diagram', 'Observation Table', 'Identification', 'Conclusion'],
    ),
    _Template(
      id: 'serial_dilution',
      title: 'Serial Dilution',
      description: 'Quantitative bacterial count using pour/spread plate method',
      subject: NotebookSubject.microbiology,
      sections: ['Aim', 'Materials', 'Procedure', 'Calculation', 'Conclusion'],
    ),
    _Template(
      id: 'blood_agar_hemolysis',
      title: 'Blood Agar Hemolysis',
      description: 'Alpha, beta, and gamma hemolysis patterns',
      subject: NotebookSubject.microbiology,
      sections: ['Aim', 'Materials', 'Procedure', 'Observation', 'Conclusion'],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _buildHeader()),
            SliverToBoxAdapter(
              child: _SubjectFilter(templates: _templates),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Templates',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Pre-structured practical notebook templates',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _SubjectFilter extends StatefulWidget {
  final List<_Template> templates;
  const _SubjectFilter({required this.templates});

  @override
  State<_SubjectFilter> createState() => _SubjectFilterState();
}

class _SubjectFilterState extends State<_SubjectFilter>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  List<_Template> _filtered(NotebookSubject? s) =>
      s == null ? widget.templates : widget.templates.where((t) => t.subject == s).toList();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TabBar(
          controller: _tab,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          dividerColor: Colors.transparent,
          indicatorColor: AppColors.kmuGreen,
          labelColor: AppColors.kmuGreen,
          unselectedLabelColor: AppColors.textSecondary,
          labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Anatomy'),
            Tab(text: 'Physiology'),
            Tab(text: 'Microbiology'),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.65,
          child: TabBarView(
            controller: _tab,
            children: [
              _TemplateGrid(templates: _filtered(null)),
              _TemplateGrid(templates: _filtered(NotebookSubject.anatomy)),
              _TemplateGrid(templates: _filtered(NotebookSubject.physiology)),
              _TemplateGrid(templates: _filtered(NotebookSubject.microbiology)),
            ],
          ),
        ),
      ],
    );
  }
}

class _TemplateGrid extends StatelessWidget {
  final List<_Template> templates;
  const _TemplateGrid({required this.templates});

  @override
  Widget build(BuildContext context) {
    if (templates.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(
          child: Text('No templates for this subject.',
              style: TextStyle(color: AppColors.textSecondary)),
        ),
      );
    }
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: templates.length,
      itemBuilder: (ctx, i) => _TemplateCard(template: templates[i], index: i),
    );
  }
}

class _TemplateCard extends StatelessWidget {
  final _Template template;
  final int index;
  const _TemplateCard({required this.template, required this.index});

  Color get subjectColor {
    switch (template.subject) {
      case NotebookSubject.anatomy: return AppColors.anatomy;
      case NotebookSubject.physiology: return AppColors.physiology;
      case NotebookSubject.microbiology: return AppColors.microbiology;
    }
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 350 + index * 60),
      curve: Curves.easeOut,
      builder: (ctx, val, child) =>
          Opacity(opacity: val, child: Transform.translate(offset: Offset(0, 12 * (1 - val)), child: child)),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF30363D)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: subjectColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(_subjectIcon(), color: subjectColor, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(template.title,
                          style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w700)),
                      Text(_subjectName(),
                          style: TextStyle(
                              color: subjectColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(template.description,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 13)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: template.sections
                  .map((s) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: subjectColor.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(s,
                            style: TextStyle(
                                color: subjectColor,
                                fontSize: 10,
                                fontWeight: FontWeight.w600)),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _useTemplate(context),
                icon: const Icon(Icons.add_rounded, size: 16),
                label: const Text('Use Template'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _subjectIcon() {
    switch (template.subject) {
      case NotebookSubject.anatomy: return Icons.favorite_rounded;
      case NotebookSubject.physiology: return Icons.water_drop_rounded;
      case NotebookSubject.microbiology: return Icons.biotech_rounded;
    }
  }

  String _subjectName() {
    switch (template.subject) {
      case NotebookSubject.anatomy: return 'Anatomy';
      case NotebookSubject.physiology: return 'Physiology';
      case NotebookSubject.microbiology: return 'Microbiology';
    }
  }

  void _useTemplate(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    final ownerId = authState is AuthAuthenticated ? authState.user.id : '';
    context.read<NotebookBloc>().add(NotebookCreateRequested(
          ownerId: ownerId,
          title: template.title,
          subject: template.subject,
          description: template.description,
        ));
    context.go('/student/notebooks');
  }
}

class _Template {
  final String id;
  final String title;
  final String description;
  final NotebookSubject subject;
  final List<String> sections;
  const _Template({
    required this.id,
    required this.title,
    required this.description,
    required this.subject,
    required this.sections,
  });
}
