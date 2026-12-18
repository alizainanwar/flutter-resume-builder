import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/resume.dart';
import '../../data/resume_controller.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../editor/editor_view.dart';
import '../export/export_controller.dart';
import '../templates/cv_templates.dart';
import '../templates/template_catalog.dart';
import '../templates/templates_view.dart';

/// Every saved CV: open, edit, duplicate, rename, export or delete.
/// All stored locally in GetStorage.
class SavedView extends StatelessWidget {
  const SavedView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<ResumeController>();
    return Scaffold(
      appBar: AppBar(title: const Text('My CVs')),
      body: SafeArea(
        child: Obx(() {
          final resumes = c.resumes;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Text(
                'Saved on this device',
                style: Theme.of(
                  context,
                ).textTheme.displaySmall?.copyWith(fontSize: 28),
              ),
              const SizedBox(height: 8),
              Text(
                resumes.length == 1
                    ? 'One CV so far. Make a copy for a different role, or start a fresh one.'
                    : '${resumes.length} CVs, ready for different roles. Tap one to open it.',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(fontSize: 14.5),
              ),
              const SizedBox(height: 24),
              for (var i = 0; i < resumes.length; i++) ...[
                FadeSlideIn(
                  index: i,
                  child: _SavedCard(
                    resume: resumes[i],
                    isActive: resumes[i].id == c.activeId.value,
                  ),
                ),
                const SizedBox(height: 16),
              ],
              AddItemButton(
                label: 'New CV',
                onPressed: () {
                  c.createResume();
                  Get.to(() => const EditorView(section: 'personal'));
                },
              ),
            ],
          );
        }),
      ),
    );
  }
}

String editedLabel(DateTime when) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(when.year, when.month, when.day);
  final diff = today.difference(day).inDays;
  if (diff <= 0) return 'Edited today';
  if (diff == 1) return 'Edited yesterday';
  if (diff < 7) return 'Edited $diff days ago';
  return 'Edited ${when.day}/${when.month}/${when.year}';
}

class _SavedCard extends StatelessWidget {
  const _SavedCard({required this.resume, required this.isActive});

  final ResumeData resume;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final c = Get.find<ResumeController>();
    final template = templateById(resume.templateId);
    return AppCard(
      padding: const EdgeInsets.all(16),
      onTap: () {
        c.select(resume.id);
        Get.to(() => const EditorView(section: 'personal'));
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 74,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.line),
                  boxShadow: softShadow(0.08),
                ),
                clipBehavior: Clip.antiAlias,
                child: CvThumbnail(
                  resume: resume,
                  templateId: resume.templateId,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            resume.title,
                            style: Theme.of(context).textTheme.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isActive)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.navy,
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                            ),
                            child: const Text(
                              'Open now',
                              style: TextStyle(
                                color: AppColors.gold,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      resume.fullName.trim().isEmpty
                          ? 'No name yet'
                          : resume.headline.trim().isEmpty
                          ? resume.fullName
                          : '${resume.fullName} · ${resume.headline}',
                      style: Theme.of(context).textTheme.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _MetaChip(
                          icon: template.icon,
                          label: template.name,
                          color: template.color,
                          background: template.background,
                        ),
                        _MetaChip(
                          icon: Icons.schedule_rounded,
                          label: editedLabel(resume.updatedAt),
                          color: AppColors.muted,
                          background: AppColors.background,
                        ),
                        _MetaChip(
                          icon: Icons.donut_large_rounded,
                          label:
                              '${(resume.completion * 100).round()}% complete',
                          color: AppColors.green,
                          background: AppColors.greenSoft,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  label: 'Export PDF',
                  icon: Icons.picture_as_pdf_rounded,
                  onPressed: () => showExportSheet(resume),
                ),
              ),
              const SizedBox(width: 10),
              _IconAction(
                icon: Icons.style_rounded,
                label: 'Templates',
                onTap: () {
                  c.select(resume.id);
                  openTemplates();
                },
              ),
              const SizedBox(width: 10),
              _IconAction(
                icon: Icons.more_horiz_rounded,
                label: 'More actions',
                onTap: () => _showActions(context, resume),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showActions(BuildContext context, ResumeData resume) {
    final c = Get.find<ResumeController>();
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.line,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(resume.title, style: Get.textTheme.titleLarge),
              const SizedBox(height: 14),
              _ActionRow(
                icon: Icons.edit_rounded,
                label: 'Edit details',
                onTap: () {
                  Get.back();
                  c.select(resume.id);
                  Get.to(() => const EditorView(section: 'personal'));
                },
              ),
              _ActionRow(
                icon: Icons.drive_file_rename_outline_rounded,
                label: 'Rename',
                onTap: () {
                  Get.back();
                  _rename(resume);
                },
              ),
              _ActionRow(
                icon: Icons.copy_rounded,
                label: 'Duplicate',
                onTap: () {
                  Get.back();
                  c.duplicate(resume.id);
                  Get.snackbar(
                    'Duplicated',
                    '${resume.title} copy is ready to edit.',
                    snackPosition: SnackPosition.BOTTOM,
                    margin: const EdgeInsets.all(16),
                  );
                },
              ),
              _ActionRow(
                icon: Icons.delete_outline_rounded,
                label: 'Delete',
                color: AppColors.coral,
                onTap: () {
                  Get.back();
                  _confirmDelete(resume);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _rename(ResumeData resume) {
    final c = Get.find<ResumeController>();
    var draft = resume.title;
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('Rename CV'),
        content: TextFormField(
          initialValue: resume.title,
          autofocus: true,
          onChanged: (v) => draft = v,
          decoration: const InputDecoration(hintText: 'e.g. Designer CV'),
        ),
        actions: [
          TextButton(onPressed: Get.back, child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.navy),
            onPressed: () {
              c.rename(resume.id, draft);
              Get.back();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(ResumeData resume) {
    final c = Get.find<ResumeController>();
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('Delete this CV?'),
        content: Text(
          '"${resume.title}" will be removed from this device. This cannot be undone.',
        ),
        actions: [
          TextButton(onPressed: Get.back, child: const Text('Keep it')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.coral),
            onPressed: () {
              c.delete(resume.id);
              Get.back();
              Get.snackbar(
                'Deleted',
                '${resume.title} was removed.',
                snackPosition: SnackPosition.BOTTOM,
                margin: const EdgeInsets.all(16),
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.background,
  });

  final IconData icon;
  final String label;
  final Color color, background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IconAction extends StatelessWidget {
  const _IconAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.line, width: 1.4),
            ),
            child: Icon(icon, color: AppColors.navy, size: 22),
          ),
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = AppColors.ink,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: color),
      title: Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.w700),
      ),
      onTap: onTap,
    );
  }
}
