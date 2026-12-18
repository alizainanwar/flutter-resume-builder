import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/resume_controller.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../editor/editor_view.dart';
import '../export/export_controller.dart';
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
                      for (var i = 0; i < templateCatalog.length; i++)
                        SizedBox(
                          width: cardWidth,
                          child: FadeSlideIn(
                            index: i,
                            child: _TemplateCard(
                              info: templateCatalog[i],
                              applied: templateCatalog[i].id == appliedId,
                              onTap: () {
                                c.select(templateCatalog[i].id);
                                Get.to(() => const TemplatePreviewView());
                              },
                            ),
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
                            'Make it yours',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Open any design to change its accent colour and font size. Your choices are saved with the CV.',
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
        actions: [
          IconButton(
            tooltip: 'Export PDF',
            icon: const Icon(Icons.picture_as_pdf_rounded),
            onPressed: () {
              if (c.usingSample) {
                Get.snackbar(
                  'Add your details first',
                  'This preview uses sample data. Add your own, then export.',
                  snackPosition: SnackPosition.BOTTOM,
                  margin: const EdgeInsets.all(16),
                );
                return;
              }
              showExportSheet(c.previewResume, templateId: c.selectedId.value);
            },
          ),
        ],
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
              const SizedBox(height: 22),
              const _CustomisePanel(),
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

/// Accent colour + font size controls for the selected template.
/// Changes preview live and are saved with the CV straight away.
class _CustomisePanel extends StatelessWidget {
  const _CustomisePanel();

  @override
  Widget build(BuildContext context) {
    final c = Get.find<TemplatesController>();
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IconTile(
                icon: Icons.tune_rounded,
                color: AppColors.navy,
                background: AppColors.goldSoft,
                size: 40,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Customise', style: theme.textTheme.titleMedium),
                    Text(
                      'Colour and font size, previewed live.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Obx(
                () => c.isCustomised
                    ? TextButton.icon(
                        onPressed: c.resetCustomisation,
                        icon: const Icon(Icons.restart_alt_rounded, size: 17),
                        label: const Text('Reset'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.muted,
                          textStyle: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'ACCENT COLOUR',
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: 1.6,
              fontSize: 11.5,
            ),
          ),
          const SizedBox(height: 12),
          Obx(
            () => Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final (name, color) in accentPalette)
                  _AccentSwatch(
                    name: name,
                    color: color,
                    selected: c.accent.value == color.toARGB32(),
                    onTap: () => c.setAccent(color.toARGB32()),
                  ),
              ],
            ),
          ),
          Obx(
            () => c.selectedId.value == 'europass'
                ? Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      'Europass keeps its official EU blue; the accent applies to the other designs.',
                      style: theme.textTheme.bodySmall,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          const SizedBox(height: 22),
          Text(
            'FONT SIZE',
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: 1.6,
              fontSize: 11.5,
            ),
          ),
          const SizedBox(height: 12),
          Obx(
            () => Row(
              children: [
                for (final (label, scale) in fontSizeOptions) ...[
                  Expanded(
                    child: _FontSizeOption(
                      label: label,
                      scale: scale,
                      selected: c.fontScale.value == scale,
                      onTap: () => c.setFontScale(scale),
                    ),
                  ),
                  if (scale != fontSizeOptions.last.$2)
                    const SizedBox(width: 10),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AccentSwatch extends StatelessWidget {
  const _AccentSwatch({
    required this.name,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '$name accent colour',
      child: InkWell(
        key: ValueKey('accent-$name'),
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? AppColors.gold : Colors.white,
              width: selected ? 3.5 : 2,
            ),
            boxShadow: softShadow(0.12),
          ),
          child: selected
              ? const Icon(Icons.check_rounded, color: Colors.white, size: 20)
              : null,
        ),
      ),
    );
  }
}

class _FontSizeOption extends StatelessWidget {
  const _FontSizeOption({
    required this.label,
    required this.scale,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final double scale;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.navy : AppColors.background,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppColors.navy : AppColors.line,
            ),
          ),
          child: Column(
            children: [
              Text(
                'Aa',
                style: TextStyle(
                  fontSize: 15 * scale + 4,
                  fontWeight: FontWeight.w800,
                  color: selected ? AppColors.gold : AppColors.ink,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : AppColors.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
