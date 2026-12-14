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

/// Templates available so far. Minimal, Creative and Academic join on Day 3.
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
    tagline:
        'Bold navy sidebar, gold accents and a timeline of your experience.',
    bestFor: 'Standing out',
    icon: Icons.auto_awesome_rounded,
    color: AppColors.navy,
    background: AppColors.goldSoft,
  ),
];

TemplateInfo templateById(String id) => templateCatalog.firstWhere(
  (t) => t.id == id,
  orElse: () => templateCatalog.last,
);
