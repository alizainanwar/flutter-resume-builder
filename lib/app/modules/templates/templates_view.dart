import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/resume_controller.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../editor/editor_view.dart';
import 'cv_templates.dart';
import 'template_catalog.dart';
import 'templates_controller.dart';

void openTemplates() {
  final active = Get.find<ResumeController>().active;
  Get.to(
    () => const TemplatesView(),
    binding: BindingsBuilder(() {
      Get.put(TemplatesController(active.templateId));
    }),
  );
}

void openTemplatePreview(String templateId) {
  Get.to(
    () => const TemplatePreviewView(),
    binding: BindingsBuilder(() {
      Get.put(TemplatesController(templateId));
    }),
  );
}

/// Gallery of every CV template with a live thumbnail of each design.
class TemplatesView extends StatelessWidget {
  const TemplatesView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<TemplatesController>();
    final resumes = Get.find<ResumeController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Templates')),
      body: SafeArea(
        child: Obx(() {
          final appliedId = resumes.active.templateId;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Text(
                'Pick a look you love',
                style: Theme.of(
                  context,
                ).textTheme.displaySmall?.copyWith(fontSize: 28),
              ),
              const SizedBox(height: 8),
              Text(
                c.usingSample
                    ? 'Previewing with sample details. Add your own and every template updates live.'
                    : 'Previewing with your details, exactly as they will print.',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(fontSize: 14.5),
              ),
              const SizedBox(height: 24),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth > 980
                      ? 4
                      : constraints.maxWidth > 620
                      ? 3
                      : 2;
                  final cardWidth =
                      (constraints.maxWidth - (columns - 1) * 16) / columns;
                  return Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      for (final t in templateCatalog)
                        SizedBox(
                          width: cardWidth,
                          child: _TemplateCard(
                            info: t,
                            applied: t.id == appliedId,
                            onTap: () {
                              c.select(t.id);
                              Get.to(() => const TemplatePreviewView());
                            },
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              AppCard(
                color: AppColors.goldSoft,
                child: Row(
                  children: [
                    const IconTile(
                      icon: Icons.palette_rounded,
                      color: AppColors.navy,
                      background: Colors.white,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'More designs on the way',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Minimal, Creative and Academic templates, plus colour and font controls, arrive next.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({
    required this.info,
    required this.applied,
    required this.onTap,
  });

  final TemplateInfo info;
  final bool applied;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = Get.find<TemplatesController>();
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.all(12),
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
              Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.line),
                      boxShadow: softShadow(0.08),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: CvThumbnail(
                      resume: c.previewResume,
                      templateId: info.id,
                    ),
                  ),
                  if (applied)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.navy,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_rounded,
                              size: 13,
                              color: AppColors.gold,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'In use',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  IconTile(
                    icon: info.icon,
                    color: info.color,
                    background: info.background,
                    size: 36,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      info.name,
                      style: Theme.of(context).textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                info.tagline,
                style: Theme.of(context).textTheme.bodySmall,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: info.background,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  'Best for: ${info.bestFor}',
                  style: TextStyle(
                    color: info.color,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Full-page live preview with a template switcher.
class TemplatePreviewView extends StatelessWidget {
  const TemplatePreviewView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<TemplatesController>();
    return Scaffold(
      appBar: AppBar(
        title: Obx(() => Text(templateById(c.selectedId.value).name)),
      ),
      body: SafeArea(
        child: Obx(() {
          final id = c.selectedId.value;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final t in templateCatalog) ...[
                      _SwitcherChip(
                        info: t,
                        selected: t.id == id,
                        onTap: () => c.select(t.id),
                      ),
                      const SizedBox(width: 10),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  final pageWidth = math.min(constraints.maxWidth, 720.0);
                  return Center(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 320),
                      switchInCurve: Curves.easeOutCubic,
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween(
                            begin: const Offset(0, 0.025),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      ),
                      child: Container(
                        key: ValueKey(id),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.line),
                          boxShadow: softShadow(0.14),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: CvTemplateView(
                          resume: c.previewResume,
                          templateId: id,
                          width: pageWidth,
                        ),
                      ),
                    ),
                  );
                },
              ),
              if (c.usingSample) ...[
                const SizedBox(height: 18),
                AppCard(
                  color: AppColors.goldSoft,
                  child: Row(
                    children: [
                      const IconTile(
                        icon: Icons.edit_note_rounded,
                        color: AppColors.navy,
                        background: Colors.white,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          'This is sample data. Add your details and this preview becomes your CV.',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: AppColors.ink,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          );
        }),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: Obx(
            () => Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        Get.to(() => const EditorView(section: 'personal')),
                    icon: const Icon(Icons.edit_rounded, size: 18),
                    label: const Text('Edit details'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.navy,
                      minimumSize: const Size.fromHeight(54),
                      side: const BorderSide(color: AppColors.line, width: 1.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: PrimaryButton(
                    label: c.isApplied
                        ? 'Template in use'
                        : 'Use this template',
                    icon: c.isApplied
                        ? Icons.check_circle_rounded
                        : Icons.auto_awesome_rounded,
                    color: c.isApplied ? AppColors.green : AppColors.navy,
                    onPressed: () {
                      if (c.isApplied) return;
                      c.applySelected();
                      Get.snackbar(
                        'Template applied',
                        '${templateById(c.selectedId.value).name} is now your CV design.',
                        snackPosition: SnackPosition.BOTTOM,
                        margin: const EdgeInsets.all(16),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SwitcherChip extends StatelessWidget {
  const _SwitcherChip({
    required this.info,
    required this.selected,
    required this.onTap,
  });

  final TemplateInfo info;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.navy : AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(
              color: selected ? AppColors.navy : AppColors.line,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                info.icon,
                size: 17,
                color: selected ? AppColors.gold : info.color,
              ),
              const SizedBox(width: 8),
              Text(
                info.name,
                style: TextStyle(
                  color: selected ? Colors.white : AppColors.ink,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
