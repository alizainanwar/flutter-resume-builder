import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/resume_controller.dart';
import '../../data/sample_data.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../editor/editor_view.dart';
import '../export/export_controller.dart';
import '../saved/saved_view.dart';
import '../templates/cv_templates.dart';
import '../templates/template_catalog.dart';
import '../templates/templates_view.dart';

class _Section {
  const _Section(
    this.key,
    this.title,
    this.subtitle,
    this.icon,
    this.color,
    this.background,
  );
  final String key, title, subtitle;
  final IconData icon;
  final Color color, background;
}

const _sections = [
  _Section(
    'personal',
    'Personal info',
    'Name, headline and contact details',
    Icons.person_rounded,
    AppColors.navy,
    AppColors.goldSoft,
  ),
  _Section(
    'experience',
    'Experience',
    'Roles, companies and achievements',
    Icons.work_rounded,
    AppColors.teal,
    AppColors.tealSoft,
  ),
  _Section(
    'education',
    'Education',
    'Degrees, schools and dates',
    Icons.school_rounded,
    AppColors.violet,
    AppColors.violetSoft,
  ),
  _Section(
    'skills',
    'Skills',
    'The strengths you want noticed',
    Icons.bolt_rounded,
    AppColors.coral,
    AppColors.coralSoft,
  ),
  _Section(
    'projects',
    'Projects',
    'Work you are proud to show',
    Icons.rocket_launch_rounded,
    AppColors.blue,
    AppColors.blueSoft,
  ),
  _Section(
    'languages',
    'Languages',
    'Languages and your level',
    Icons.language_rounded,
    AppColors.pink,
    AppColors.pinkSoft,
  ),
];

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<ResumeController>();
    return Scaffold(
      body: SafeArea(
        child: Obx(() {
          final r = c.active;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.navy,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(
                      Icons.description_rounded,
                      color: AppColors.gold,
                      size: 23,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Resume Builder',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          'Your career, beautifully presented',
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Text(
                'Build a CV that\ngets you noticed.',
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 10),
              Text(
                'Fill in your details once, then style them with premium templates and export a polished PDF.',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(fontSize: 14.5),
              ),
              const SizedBox(height: 24),
              FadeSlideIn(
                child: _HeroCard(
                  name: r.displayName,
                  headline: r.headline.trim().isEmpty
                      ? 'Add your headline to get started'
                      : r.headline,
                  initials: r.initials,
                  completion: r.completion,
                  onContinue: () =>
                      Get.to(() => const EditorView(section: 'personal')),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: PrimaryButton(
                      label: 'Export PDF',
                      icon: Icons.picture_as_pdf_rounded,
                      color: AppColors.teal,
                      onPressed: () {
                        if (r.fullName.trim().isEmpty) {
                          Get.snackbar(
                            'Add your name first',
                            'Fill in your personal info, then export your PDF.',
                            snackPosition: SnackPosition.BOTTOM,
                            margin: const EdgeInsets.all(16),
                          );
                          return;
                        }
                        showExportSheet(r);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Get.to(() => const SavedView()),
                      icon: const Icon(Icons.folder_copy_rounded, size: 19),
                      label: Text(
                        c.resumes.length == 1
                            ? 'My CVs'
                            : 'My CVs (${c.resumes.length})',
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.navy,
                        backgroundColor: AppColors.surface,
                        minimumSize: const Size.fromHeight(54),
                        side: const BorderSide(
                          color: AppColors.line,
                          width: 1.4,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              SectionHeader(
                title: 'Templates',
                subtitle: 'Live designs, styled with your details.',
                trailing: TextButton(
                  onPressed: openTemplates,
                  child: const Text('See all'),
                ),
              ),
              const SizedBox(height: 16),
              _TemplateStrip(activeTemplateId: r.templateId),
              const SizedBox(height: 28),
              const SectionHeader(
                title: 'Your CV sections',
                subtitle: 'Tap a section to add or edit its details.',
              ),
              const SizedBox(height: 16),
              for (var i = 0; i < _sections.length; i++)
                FadeSlideIn(
                  index: i,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _SectionTile(
                      section: _sections[i],
                      detail: _detailFor(_sections[i].key, c),
                      done: _doneFor(_sections[i].key, c),
                      onTap: () =>
                          Get.to(() => EditorView(section: _sections[i].key)),
                    ),
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }

  String _detailFor(String key, ResumeController c) {
    final r = c.active;
    return switch (key) {
      'personal' => r.email.trim().isEmpty ? 'Not started' : r.email,
      'experience' =>
        r.experience.isEmpty
            ? 'No roles yet'
            : '${r.experience.length} role${r.experience.length == 1 ? '' : 's'} added',
      'education' =>
        r.education.isEmpty
            ? 'No education yet'
            : '${r.education.length} entr${r.education.length == 1 ? 'y' : 'ies'} added',
      'skills' =>
        r.skills.isEmpty
            ? 'No skills yet'
            : '${r.skills.length} skill${r.skills.length == 1 ? '' : 's'} added',
      'projects' =>
        r.projects.isEmpty
            ? 'No projects yet'
            : '${r.projects.length} project${r.projects.length == 1 ? '' : 's'} added',
      'languages' =>
        r.languages.isEmpty
            ? 'No languages yet'
            : '${r.languages.length} language${r.languages.length == 1 ? '' : 's'} added',
      _ => '',
    };
  }

  bool _doneFor(String key, ResumeController c) {
    final r = c.active;
    return switch (key) {
      'personal' => r.fullName.trim().isNotEmpty && r.email.trim().isNotEmpty,
      'experience' => r.experience.any((e) => e.role.trim().isNotEmpty),
      'education' => r.education.any((e) => e.school.trim().isNotEmpty),
      'skills' => r.skills.isNotEmpty,
      'projects' => r.projects.any((e) => e.name.trim().isNotEmpty),
      'languages' => r.languages.any((e) => e.name.trim().isNotEmpty),
      _ => false,
    };
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.name,
    required this.headline,
    required this.initials,
    required this.completion,
    required this.onContinue,
  });
  final String name, headline, initials;
  final double completion;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(26),
        boxShadow: softShadow(0.16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.gold,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: const Text(
                        'MY CV',
                        style: TextStyle(
                          color: AppColors.navy,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      headline,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.72),
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              ProgressRing(value: completion),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              CircleAvatar(
                radius: 21,
                backgroundColor: AppColors.navySoft,
                child: Text(
                  initials,
                  style: const TextStyle(
                    color: AppColors.gold,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  completion >= 1
                      ? 'Looking complete. Time to style it.'
                      : 'A few details left and your CV is ready to style.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.78),
                    fontSize: 13.5,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: completion == 0 ? 'Start my CV' : 'Continue editing',
            icon: Icons.arrow_forward_rounded,
            color: AppColors.gold,
            foreground: AppColors.navy,
            onPressed: onContinue,
          ),
        ],
      ),
    );
  }
}

class _SectionTile extends StatelessWidget {
  const _SectionTile({
    required this.section,
    required this.detail,
    required this.done,
    required this.onTap,
  });
  final _Section section;
  final String detail;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Row(
        children: [
          IconTile(
            icon: section.icon,
            color: section.color,
            background: section.background,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  section.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  detail,
                  style: Theme.of(context).textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (done)
            Container(
              padding: const EdgeInsets.all(5),
              decoration: const BoxDecoration(
                color: AppColors.greenSoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                size: 15,
                color: AppColors.green,
              ),
            )
          else
            const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
        ],
      ),
    );
  }
}

/// Horizontally scrolling live template thumbnails on the home screen.
class _TemplateStrip extends StatelessWidget {
  const _TemplateStrip({required this.activeTemplateId});
  final String activeTemplateId;

  @override
  Widget build(BuildContext context) {
    final c = Get.find<ResumeController>();
    final preview = c.active.fullName.trim().isEmpty
        ? sampleResume()
        : c.active;
    return SizedBox(
      height: 232,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: templateCatalog.length,
        separatorBuilder: (_, _) => const SizedBox(width: 14),
        itemBuilder: (context, i) {
          final t = templateCatalog[i];
          final applied = t.id == activeTemplateId;
          return SizedBox(
            width: 138,
            child: Material(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.card),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.card),
                onTap: () => openTemplatePreview(t.id),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    border: Border.all(
                      color: applied ? AppColors.gold : AppColors.line,
                      width: applied ? 2 : 1,
                    ),
                    boxShadow: softShadow(),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.line),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: CvThumbnail(resume: preview, templateId: t.id),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              t.name,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.ink,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (applied)
                            const Icon(
                              Icons.check_circle_rounded,
                              size: 17,
                              color: AppColors.green,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
