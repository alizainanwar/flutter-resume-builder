import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/resume.dart';
import '../../data/resume_controller.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'editor_controller.dart';

const _tabs = [
  ('personal', 'Personal'),
  ('experience', 'Experience'),
  ('education', 'Education'),
  ('skills', 'Skills'),
  ('projects', 'Projects'),
  ('languages', 'Languages'),
];

class EditorView extends StatelessWidget {
  const EditorView({super.key, required this.section});
  final String section;

  @override
  Widget build(BuildContext context) {
    final editor = Get.put(EditorController(section), tag: section);
    final c = Get.find<ResumeController>();
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Edit CV',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Obx(
              () => Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.goldSoft,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    '${(c.active.completion * 100).round()}% complete',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.navy,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: Obx(
              () => ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 6,
                ),
                children: _tabs.map((t) {
                  final selected = editor.section.value == t.$1;
                  return Padding(
                    padding: const EdgeInsets.only(right: 9),
                    child: ChoiceChip(
                      label: Text(t.$2),
                      selected: selected,
                      onSelected: (_) => editor.select(t.$1),
                      showCheckmark: false,
                      backgroundColor: AppColors.surface,
                      selectedColor: AppColors.navy,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : AppColors.ink,
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                      ),
                      side: const BorderSide(color: AppColors.line),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              final r = c.active;
              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 240),
                child: ListView(
                  key: ValueKey(editor.section.value),
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 36),
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 720),
                        child: switch (editor.section.value) {
                          'experience' => _ExperienceForm(c: c, r: r),
                          'education' => _EducationForm(c: c, r: r),
                          'skills' => _SkillsForm(c: c, r: r, editor: editor),
                          'projects' => _ProjectsForm(c: c, r: r),
                          'languages' => _LanguagesForm(c: c, r: r),
                          _ => _PersonalForm(c: c, r: r),
                        },
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

Widget _gap([double h = 16]) => SizedBox(height: h);

class _PersonalForm extends StatelessWidget {
  const _PersonalForm({required this.c, required this.r});
  final ResumeController c;
  final ResumeData r;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(
          title: 'Personal info',
          subtitle: 'This is the first thing a recruiter reads. Make it count.',
        ),
        _gap(20),
        AppCard(
          child: Column(
            children: [
              AppTextField(
                label: 'Full name',
                initialValue: r.fullName,
                hint: 'e.g. Jordan Avery',
                icon: Icons.person_rounded,
                onChanged: (v) {
                  r.fullName = v;
                  c.touch();
                },
              ),
              _gap(),
              AppTextField(
                label: 'Headline',
                initialValue: r.headline,
                hint: 'e.g. Product Designer',
                icon: Icons.badge_rounded,
                onChanged: (v) {
                  r.headline = v;
                  c.touch();
                },
              ),
              _gap(),
              AppTextField(
                label: 'Email',
                initialValue: r.email,
                hint: 'you@example.com',
                icon: Icons.mail_rounded,
                keyboardType: TextInputType.emailAddress,
                onChanged: (v) {
                  r.email = v;
                  c.touch();
                },
              ),
              _gap(),
              AppTextField(
                label: 'Phone',
                initialValue: r.phone,
                hint: '+1 555 010 2030',
                icon: Icons.phone_rounded,
                keyboardType: TextInputType.phone,
                onChanged: (v) {
                  r.phone = v;
                  c.touch();
                },
              ),
              _gap(),
              AppTextField(
                label: 'City',
                initialValue: r.city,
                hint: 'e.g. Springfield',
                icon: Icons.location_on_rounded,
                onChanged: (v) {
                  r.city = v;
                  c.touch();
                },
              ),
              _gap(),
              AppTextField(
                label: 'Website / portfolio',
                initialValue: r.website,
                hint: 'yourname.example.com',
                icon: Icons.link_rounded,
                keyboardType: TextInputType.url,
                onChanged: (v) {
                  r.website = v;
                  c.touch();
                },
              ),
            ],
          ),
        ),
        _gap(),
        AppCard(
          child: AppTextField(
            label: 'Professional summary',
            initialValue: r.summary,
            hint:
                'Two or three sentences about your experience and what you do best.',
            maxLines: 5,
            onChanged: (v) {
              r.summary = v;
              c.touch();
            },
          ),
        ),
        _gap(20),
        _SavedNote(),
      ],
    );
  }
}

class _SavedNote extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.lock_rounded, size: 15, color: AppColors.muted),
        const SizedBox(width: 7),
        Flexible(
          child: Text(
            'Saved automatically on this device only',
            style: Theme.of(context).textTheme.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({
    required this.title,
    required this.onDelete,
    required this.children,
  });
  final String title;
  final VoidCallback onDelete;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: 'Remove',
                onPressed: onDelete,
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.coral,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }
}

class _ExperienceForm extends StatelessWidget {
  const _ExperienceForm({required this.c, required this.r});
  final ResumeController c;
  final ResumeData r;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(
          title: 'Experience',
          subtitle:
              'Newest role first. Short, achievement-led lines work best.',
        ),
        _gap(20),
        if (r.experience.isEmpty)
          const EmptyState(
            icon: Icons.work_rounded,
            title: 'No experience yet',
            message: 'Add your most recent role, internship or freelance work.',
          )
        else
          ...r.experience.asMap().entries.map((entry) {
            final e = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _ItemCard(
                title: e.role.trim().isEmpty ? 'Role ${entry.key + 1}' : e.role,
                onDelete: () {
                  r.experience.remove(e);
                  c.touch();
                },
                children: [
                  AppTextField(
                    key: ValueKey('${e.id}-role'),
                    label: 'Job title',
                    initialValue: e.role,
                    hint: 'e.g. Senior Designer',
                    onChanged: (v) {
                      e.role = v;
                      c.touch();
                    },
                  ),
                  _gap(),
                  AppTextField(
                    key: ValueKey('${e.id}-company'),
                    label: 'Company',
                    initialValue: e.company,
                    hint: 'e.g. Northwind Studio',
                    onChanged: (v) {
                      e.company = v;
                      c.touch();
                    },
                  ),
                  _gap(),
                  AppTextField(
                    key: ValueKey('${e.id}-loc'),
                    label: 'Location',
                    initialValue: e.location,
                    hint: 'City or Remote',
                    onChanged: (v) {
                      e.location = v;
                      c.touch();
                    },
                  ),
                  _gap(),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          key: ValueKey('${e.id}-start'),
                          label: 'Start',
                          initialValue: e.start,
                          hint: '2021',
                          onChanged: (v) {
                            e.start = v;
                            c.touch();
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppTextField(
                          key: ValueKey('${e.id}-end'),
                          label: 'End',
                          initialValue: e.end,
                          hint: 'Present',
                          onChanged: (v) {
                            e.end = v;
                            c.touch();
                          },
                        ),
                      ),
                    ],
                  ),
                  _gap(),
                  AppTextField(
                    key: ValueKey('${e.id}-desc'),
                    label: 'What you did',
                    initialValue: e.description,
                    hint: 'One achievement per line.',
                    maxLines: 4,
                    onChanged: (v) {
                      e.description = v;
                      c.touch();
                    },
                  ),
                ],
              ),
            );
          }),
        _gap(6),
        AddItemButton(
          label: 'Add experience',
          onPressed: () {
            r.experience.add(Experience());
            c.touch();
          },
        ),
      ],
    );
  }
}

class _EducationForm extends StatelessWidget {
  const _EducationForm({required this.c, required this.r});
  final ResumeController c;
  final ResumeData r;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(
          title: 'Education',
          subtitle: 'Degrees, diplomas and courses that support your story.',
        ),
        _gap(20),
        if (r.education.isEmpty)
          const EmptyState(
            icon: Icons.school_rounded,
            title: 'No education yet',
            message: 'Add your degree, school or a relevant course.',
          )
        else
          ...r.education.asMap().entries.map((entry) {
            final e = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _ItemCard(
                title: e.school.trim().isEmpty
                    ? 'Education ${entry.key + 1}'
                    : e.school,
                onDelete: () {
                  r.education.remove(e);
                  c.touch();
                },
                children: [
                  AppTextField(
                    key: ValueKey('${e.id}-school'),
                    label: 'School / university',
                    initialValue: e.school,
                    hint: 'e.g. Springfield State University',
                    onChanged: (v) {
                      e.school = v;
                      c.touch();
                    },
                  ),
                  _gap(),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          key: ValueKey('${e.id}-degree'),
                          label: 'Degree',
                          initialValue: e.degree,
                          hint: 'BSc, BFA, MSc',
                          onChanged: (v) {
                            e.degree = v;
                            c.touch();
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppTextField(
                          key: ValueKey('${e.id}-field'),
                          label: 'Field',
                          initialValue: e.field,
                          hint: 'e.g. Design',
                          onChanged: (v) {
                            e.field = v;
                            c.touch();
                          },
                        ),
                      ),
                    ],
                  ),
                  _gap(),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          key: ValueKey('${e.id}-start'),
                          label: 'Start',
                          initialValue: e.start,
                          hint: '2014',
                          onChanged: (v) {
                            e.start = v;
                            c.touch();
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppTextField(
                          key: ValueKey('${e.id}-end'),
                          label: 'End',
                          initialValue: e.end,
                          hint: '2018',
                          onChanged: (v) {
                            e.end = v;
                            c.touch();
                          },
                        ),
                      ),
                    ],
                  ),
                  _gap(),
                  AppTextField(
                    key: ValueKey('${e.id}-details'),
                    label: 'Details (optional)',
                    initialValue: e.details,
                    hint: 'Honours, thesis, relevant coursework.',
                    maxLines: 3,
                    onChanged: (v) {
                      e.details = v;
                      c.touch();
                    },
                  ),
                ],
              ),
            );
          }),
        _gap(6),
        AddItemButton(
          label: 'Add education',
          onPressed: () {
            r.education.add(Education());
            c.touch();
          },
        ),
      ],
    );
  }
}

class _SkillsForm extends StatelessWidget {
  const _SkillsForm({required this.c, required this.r, required this.editor});
  final ResumeController c;
  final ResumeData r;
  final EditorController editor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(
          title: 'Skills',
          subtitle: 'Add the skills a recruiter should spot in five seconds.',
        ),
        _gap(20),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      key: ValueKey('skill-${r.skills.length}'),
                      decoration: const InputDecoration(
                        hintText: 'Type a skill, e.g. Figma',
                      ),
                      textInputAction: TextInputAction.done,
                      onChanged: (v) => editor.skillDraft.value = v,
                      onSubmitted: (_) => _add(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    onPressed: _add,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.navy,
                      minimumSize: const Size(54, 54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
              _gap(18),
              if (r.skills.isEmpty)
                Text(
                  'No skills yet. Aim for 6 to 10 focused skills.',
                  style: Theme.of(context).textTheme.bodySmall,
                )
              else
                Wrap(
                  spacing: 9,
                  runSpacing: 9,
                  children: r.skills
                      .map(
                        (s) => Chip(
                          label: Text(s),
                          onDeleted: () {
                            r.skills.remove(s);
                            c.touch();
                          },
                          deleteIconColor: AppColors.coral,
                          backgroundColor: AppColors.goldSoft,
                          side: BorderSide.none,
                          labelStyle: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.navy,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                        ),
                      )
                      .toList(),
                ),
            ],
          ),
        ),
      ],
    );
  }

  void _add() {
    final value = editor.skillDraft.value.trim();
    if (value.isEmpty || r.skills.contains(value)) return;
    r.skills.add(value);
    editor.skillDraft.value = '';
    c.touch();
  }
}

class _ProjectsForm extends StatelessWidget {
  const _ProjectsForm({required this.c, required this.r});
  final ResumeController c;
  final ResumeData r;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(
          title: 'Projects',
          subtitle: 'Show the work, the tools and the result.',
        ),
        _gap(20),
        if (r.projects.isEmpty)
          const EmptyState(
            icon: Icons.rocket_launch_rounded,
            title: 'No projects yet',
            message: 'Add a project you built, designed or shipped.',
          )
        else
          ...r.projects.asMap().entries.map((entry) {
            final e = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _ItemCard(
                title: e.name.trim().isEmpty
                    ? 'Project ${entry.key + 1}'
                    : e.name,
                onDelete: () {
                  r.projects.remove(e);
                  c.touch();
                },
                children: [
                  AppTextField(
                    key: ValueKey('${e.id}-name'),
                    label: 'Project name',
                    initialValue: e.name,
                    hint: 'e.g. Calm Inbox',
                    onChanged: (v) {
                      e.name = v;
                      c.touch();
                    },
                  ),
                  _gap(),
                  AppTextField(
                    key: ValueKey('${e.id}-link'),
                    label: 'Link (optional)',
                    initialValue: e.link,
                    hint: 'project.example.com',
                    onChanged: (v) {
                      e.link = v;
                      c.touch();
                    },
                  ),
                  _gap(),
                  AppTextField(
                    key: ValueKey('${e.id}-tools'),
                    label: 'Tools used',
                    initialValue: e.tools,
                    hint: 'e.g. Flutter, Firebase',
                    onChanged: (v) {
                      e.tools = v;
                      c.touch();
                    },
                  ),
                  _gap(),
                  AppTextField(
                    key: ValueKey('${e.id}-desc'),
                    label: 'Description',
                    initialValue: e.description,
                    hint: 'What it does and what you owned.',
                    maxLines: 3,
                    onChanged: (v) {
                      e.description = v;
                      c.touch();
                    },
                  ),
                ],
              ),
            );
          }),
        _gap(6),
        AddItemButton(
          label: 'Add project',
          onPressed: () {
            r.projects.add(Project());
            c.touch();
          },
        ),
      ],
    );
  }
}

const _levels = ['Native', 'Fluent', 'Professional', 'Conversational', 'Basic'];

class _LanguagesForm extends StatelessWidget {
  const _LanguagesForm({required this.c, required this.r});
  final ResumeController c;
  final ResumeData r;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(
          title: 'Languages',
          subtitle: 'Be honest about your level. Recruiters may test it.',
        ),
        _gap(20),
        if (r.languages.isEmpty)
          const EmptyState(
            icon: Icons.language_rounded,
            title: 'No languages yet',
            message: 'Add every language you can work in.',
          )
        else
          ...r.languages.asMap().entries.map((entry) {
            final e = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _ItemCard(
                title: e.name.trim().isEmpty
                    ? 'Language ${entry.key + 1}'
                    : e.name,
                onDelete: () {
                  r.languages.remove(e);
                  c.touch();
                },
                children: [
                  AppTextField(
                    key: ValueKey('${e.id}-name'),
                    label: 'Language',
                    initialValue: e.name,
                    hint: 'e.g. English',
                    onChanged: (v) {
                      e.name = v;
                      c.touch();
                    },
                  ),
                  _gap(),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _levels.map((level) {
                      final selected = e.level == level;
                      return ChoiceChip(
                        label: Text(level),
                        selected: selected,
                        showCheckmark: false,
                        onSelected: (_) {
                          e.level = level;
                          c.touch();
                        },
                        backgroundColor: AppColors.background,
                        selectedColor: AppColors.navy,
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : AppColors.ink,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                        side: const BorderSide(color: AppColors.line),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            );
          }),
        _gap(6),
        AddItemButton(
          label: 'Add language',
          onPressed: () {
            r.languages.add(LanguageItem());
            c.touch();
          },
        ),
      ],
    );
  }
}
