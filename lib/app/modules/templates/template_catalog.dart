import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// One CV template in the gallery.
class TemplateInfo {
  const TemplateInfo({
    required this.id,
    required this.name,
    required this.tagline,
    required this.bestFor,
    required this.icon,
    required this.color,
    required this.background,
  });

  final String id;
  final String name;
  final String tagline;
  final String bestFor;
  final IconData icon;
  final Color color;
  final Color background;
}

/// Every standard CV format, so there is a design for any application.
const templateCatalog = <TemplateInfo>[
  TemplateInfo(
    id: 'ats',
    name: 'ATS Classic',
    tagline:
        'Clean single column that applicant tracking systems read perfectly.',
    bestFor: 'Online job portals',
    icon: Icons.fact_check_rounded,
    color: AppColors.teal,
    background: AppColors.tealSoft,
  ),
  TemplateInfo(
    id: 'europass',
    name: 'Europass',
    tagline:
        'The official European CV format, with dated sections and language levels.',
    bestFor: 'Europe & scholarships',
    icon: Icons.public_rounded,
    color: AppColors.blue,
    background: AppColors.blueSoft,
  ),
  TemplateInfo(
    id: 'modern',
    name: 'Modern',
    tagline: 'Bold sidebar, gold accents and a timeline of your experience.',
    bestFor: 'Standing out',
    icon: Icons.auto_awesome_rounded,
    color: AppColors.navy,
    background: AppColors.goldSoft,
  ),
  TemplateInfo(
    id: 'minimal',
    name: 'Minimal',
    tagline:
        'Quiet typography and generous white space. Nothing to distract from you.',
    bestFor: 'Design & tech roles',
    icon: Icons.horizontal_rule_rounded,
    color: AppColors.ink,
    background: Color(0xFFECEEF3),
  ),
  TemplateInfo(
    id: 'creative',
    name: 'Creative',
    tagline:
        'A bold colour header and numbered story cards that show your personality.',
    bestFor: 'Creative industries',
    icon: Icons.brush_rounded,
    color: AppColors.coral,
    background: AppColors.coralSoft,
  ),
  TemplateInfo(
    id: 'academic',
    name: 'Academic',
    tagline:
        'Formal serif layout with education first, the way universities expect it.',
    bestFor: 'Research & teaching',
    icon: Icons.school_rounded,
    color: AppColors.violet,
    background: AppColors.violetSoft,
  ),
  TemplateInfo(
    id: 'executive',
    name: 'Executive',
    tagline: 'Corporate and confident, with a summary panel and a skills grid.',
    bestFor: 'Senior & management',
    icon: Icons.business_center_rounded,
    color: AppColors.green,
    background: AppColors.greenSoft,
  ),
];

TemplateInfo templateById(String id) => templateCatalog.firstWhere(
  (t) => t.id == id,
  orElse: () => templateCatalog.firstWhere((t) => t.id == 'modern'),
);

/// Accent colours the user can apply to a template. Flat solid colours only.
const accentPalette = <(String, Color)>[
  ('Navy', AppColors.navy),
  ('Teal', AppColors.teal),
  ('Blue', AppColors.blue),
  ('Violet', AppColors.violet),
  ('Coral', AppColors.coral),
  ('Pink', AppColors.pink),
  ('Green', AppColors.green),
  ('Gold', Color(0xFF9A7B14)),
  ('Charcoal', Color(0xFF2B2F36)),
  ('Burgundy', Color(0xFF7B2231)),
];

/// Font size choices for the CV body text.
const fontSizeOptions = <(String, double)>[
  ('Compact', 0.9),
  ('Standard', 1.0),
  ('Large', 1.1),
];
