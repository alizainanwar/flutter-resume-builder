import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../data/models/resume.dart';

/// Builds an A4 PDF of a CV in the chosen template, mirroring the
/// on-screen design (same accent colour and font size). Flat solid
/// colours only, like the rest of the app.
Future<Uint8List> buildResumePdf(ResumeData resume, {String? templateId}) {
  final cv = _PdfCv(resume, templateId ?? resume.templateId);
  final doc = pw.Document(
    title: '${resume.displayName} - CV',
    author: resume.displayName,
  );
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: cv.pageMargin,
      build: (context) => cv.pages(),
    ),
  );
  return doc.save();
}

/// Safe file name for the exported PDF, e.g. `jordan-avery-cv.pdf`.
String pdfFileName(ResumeData resume) {
  final base = resume.fullName.trim().isEmpty ? resume.title : resume.fullName;
  final slug = base
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  return '${slug.isEmpty ? 'my' : slug}-cv.pdf';
}

const _ink = PdfColor.fromInt(0xFF141A2E);
const _muted = PdfColor.fromInt(0xFF6B7280);
const _line = PdfColor.fromInt(0xFFE7E2D6);
const _gold = PdfColor.fromInt(0xFFC9A227);
const _euBlue = PdfColor.fromInt(0xFF0B3D91);
const _euBlueSoft = PdfColor.fromInt(0xFFE8EEF9);
const _body = PdfColor.fromInt(0xFF3D465E);

class _PdfCv {
  _PdfCv(this.r, this.templateId);

  final ResumeData r;
  final String templateId;

  PdfColor get accent =>
      templateId == 'europass' ? _euBlue : PdfColor.fromInt(r.accentColor);

  /// Pale tint of the accent (mixed towards white), for chips and panels.
  PdfColor get accentSoft {
    final c = accent;
    double mix(double v) => v + (1 - v) * 0.9;
    return PdfColor(mix(c.red), mix(c.green), mix(c.blue));
  }

  bool get serif => templateId == 'academic';
  double get scale => r.fontScale;

  pw.EdgeInsets get pageMargin => switch (templateId) {
    'modern' || 'creative' => pw.EdgeInsets.zero,
    _ => const pw.EdgeInsets.fromLTRB(44, 40, 44, 40),
  };

  List<String> get contacts => [
    r.email,
    r.phone,
    r.city,
    r.website,
  ].map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  List<Experience> get experience =>
      r.experience.where((e) => e.role.trim().isNotEmpty).toList();
  List<Education> get education =>
      r.education.where((e) => e.school.trim().isNotEmpty).toList();
  List<Project> get projects =>
      r.projects.where((p) => p.name.trim().isNotEmpty).toList();
  List<LanguageItem> get languages =>
      r.languages.where((l) => l.name.trim().isNotEmpty).toList();

  static String dates(String start, String end) {
    final a = start.trim(), b = end.trim();
    if (a.isEmpty) return b;
    if (b.isEmpty) return a;
    return '$a - $b';
  }

  static List<String> bullets(String text) => text
      .split('\n')
      .map((e) => e.trim().replaceFirst(RegExp(r'^[-•]\s*'), ''))
      .where((e) => e.isNotEmpty)
      .toList();

  pw.TextStyle style(
    double size, {
    bool bold = false,
    PdfColor color = _ink,
    double height = 1.45,
    double spacing = 0,
  }) => pw.TextStyle(
    font: serif
        ? (bold ? pw.Font.timesBold() : pw.Font.times())
        : (bold ? pw.Font.helveticaBold() : pw.Font.helvetica()),
    fontSize: size * scale,
    color: color,
    lineSpacing: (height - 1) * size * scale,
    letterSpacing: spacing,
  );

  List<pw.Widget> pages() => switch (templateId) {
    'ats' => _ats(),
    'europass' => _europass(),
    'minimal' => _minimal(),
    'creative' => _creative(),
    'academic' => _academic(),
    'executive' => _executive(),
    _ => _modern(),
  };

  // -- Shared section pieces -------------------------------------------------

  pw.Widget heading(String title, {PdfColor? color, bool rule = true}) {
    final c = color ?? accent;
    return pw.Padding(
      padding: const pw.EdgeInsets.only(top: 16, bottom: 7),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title.toUpperCase(),
            style: style(11, bold: true, color: c, spacing: 1.6),
          ),
          if (rule) ...[
            pw.SizedBox(height: 5),
            pw.Container(height: 1.4, color: c),
          ],
        ],
      ),
    );
  }

  pw.Widget bulletList(String text, {PdfColor color = _body}) {
    final items = bullets(text);
    if (items.isEmpty) return pw.SizedBox();
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        for (final item in items)
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 2),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Padding(
                  padding: const pw.EdgeInsets.only(top: 5, right: 7),
                  child: pw.Container(
                    width: 4,
                    height: 4,
                    decoration: pw.BoxDecoration(
                      color: accent,
                      shape: pw.BoxShape.circle,
                    ),
                  ),
                ),
                pw.Expanded(
                  child: pw.Text(item, style: style(10.5, color: color)),
                ),
              ],
            ),
          ),
      ],
    );
  }

  pw.Widget experienceBlock({PdfColor titleColor = _ink}) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      for (final e in experience)
        pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 12),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    child: pw.Text(
                      e.role.trim(),
                      style: style(12, bold: true, color: titleColor),
                    ),
                  ),
                  if (dates(e.start, e.end).isNotEmpty)
                    pw.Text(
                      dates(e.start, e.end),
                      style: style(10, bold: true, color: accent),
                    ),
                ],
              ),
              pw.Text(
                [
                  e.company.trim(),
                  e.location.trim(),
                ].where((s) => s.isNotEmpty).join('  |  '),
                style: style(10.5, color: _muted),
              ),
              bulletList(e.description),
            ],
          ),
        ),
    ],
  );

  pw.Widget educationBlock() => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      for (final e in education)
        pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 10),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    child: pw.Text(
                      [
                        e.degree.trim(),
                        e.field.trim(),
                      ].where((s) => s.isNotEmpty).join(', '),
                      style: style(12, bold: true),
                    ),
                  ),
                  if (dates(e.start, e.end).isNotEmpty)
                    pw.Text(
                      dates(e.start, e.end),
                      style: style(10, bold: true, color: accent),
                    ),
                ],
              ),
              pw.Text(e.school.trim(), style: style(10.5, color: _muted)),
              if (e.details.trim().isNotEmpty)
                pw.Padding(
                  padding: const pw.EdgeInsets.only(top: 2),
                  child: pw.Text(
                    e.details.trim(),
                    style: style(10.5, color: _body),
                  ),
                ),
            ],
          ),
        ),
    ],
  );

  pw.Widget projectsBlock() => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      for (final p in projects)
        pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 10),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    child: pw.Text(p.name.trim(), style: style(12, bold: true)),
                  ),
                  if (p.link.trim().isNotEmpty)
                    pw.Text(p.link.trim(), style: style(9.5, color: accent)),
                ],
              ),
              if (p.description.trim().isNotEmpty)
                pw.Text(p.description.trim(), style: style(10.5, color: _body)),
              if (p.tools.trim().isNotEmpty)
                pw.Text(
                  p.tools.trim(),
                  style: style(9.5, bold: true, color: _muted),
                ),
            ],
          ),
        ),
    ],
  );

  pw.Widget skillChips({bool onDark = false}) => pw.Wrap(
    spacing: 6,
    runSpacing: 6,
    children: [
      for (final s in r.skills)
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: pw.BoxDecoration(
            color: onDark ? PdfColors.white : accentSoft,
            borderRadius: pw.BorderRadius.circular(9),
          ),
          child: pw.Text(
            s,
            style: style(9.5, bold: true, color: onDark ? _ink : accent),
          ),
        ),
    ],
  );

  pw.Widget languagesBlock({PdfColor color = _body}) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      for (final l in languages)
        pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 4),
          child: pw.Row(
            children: [
              pw.Expanded(
                child: pw.Text(
                  l.name.trim(),
                  style: style(10.5, bold: true, color: color),
                ),
              ),
              pw.Text(l.level.trim(), style: style(10, color: color)),
            ],
          ),
        ),
    ],
  );

  /// The standard single-column sections, in template order.
  List<pw.Widget> sections({bool educationFirst = false, bool chips = true}) {
    final exp = experience.isEmpty
        ? <pw.Widget>[]
        : [heading('Experience'), experienceBlock()];
    final edu = education.isEmpty
        ? <pw.Widget>[]
        : [heading('Education'), educationBlock()];
    return [
      if (r.summary.trim().isNotEmpty) ...[
        heading('Profile'),
        pw.Text(r.summary.trim(), style: style(10.5, color: _body)),
      ],
      ...(educationFirst ? [...edu, ...exp] : [...exp, ...edu]),
      if (r.skills.isNotEmpty) ...[
        heading('Skills'),
        if (chips)
          skillChips()
        else
          pw.Text(r.skills.join(', '), style: style(10.5, color: _body)),
      ],
      if (projects.isNotEmpty) ...[heading('Projects'), projectsBlock()],
      if (languages.isNotEmpty) ...[heading('Languages'), languagesBlock()],
    ];
  }

  // -- Templates ---------------------------------------------------------------

  List<pw.Widget> _ats() => [
    pw.Center(
      child: pw.Column(
        children: [
          pw.Text(r.displayName, style: style(24, bold: true)),
          if (r.headline.trim().isNotEmpty)
            pw.Text(r.headline.trim(), style: style(12, color: _muted)),
          if (contacts.isNotEmpty)
            pw.Padding(
              padding: const pw.EdgeInsets.only(top: 6),
              child: pw.Text(
                contacts.join('  |  '),
                style: style(10, color: _body),
                textAlign: pw.TextAlign.center,
              ),
            ),
        ],
      ),
    ),
    pw.SizedBox(height: 10),
    pw.Container(height: 1.6, color: _ink),
    ...sections(chips: false),
  ];

  List<pw.Widget> _europass() => [
    pw.Row(
      children: [
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: pw.BoxDecoration(
            color: _euBlue,
            borderRadius: pw.BorderRadius.circular(5),
          ),
          child: pw.Text(
            'europass',
            style: style(11, bold: true, color: PdfColors.white),
          ),
        ),
        pw.SizedBox(width: 12),
        pw.Text(
          'CURRICULUM VITAE',
          style: style(10, bold: true, color: _euBlue, spacing: 2.2),
        ),
      ],
    ),
    pw.SizedBox(height: 14),
    pw.Text(r.displayName, style: style(25, bold: true, color: _euBlue)),
    if (r.headline.trim().isNotEmpty)
      pw.Text(r.headline.trim(), style: style(12.5, color: _muted)),
    if (contacts.isNotEmpty)
      pw.Container(
        margin: const pw.EdgeInsets.only(top: 14),
        padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: pw.BoxDecoration(
          color: _euBlueSoft,
          borderRadius: pw.BorderRadius.circular(10),
        ),
        child: pw.Wrap(
          spacing: 20,
          runSpacing: 5,
          children: [for (final c in contacts) pw.Text(c, style: style(10))],
        ),
      ),
    ...sections(),
  ];

  List<pw.Widget> _modern() {
    // Direct Columns inside Partitions: wrapping them in Container/Padding
    // breaks multi-page spanning in the pdf package, so the sidebar colour
    // is painted per block instead.
    final sidebarItems = <pw.Widget>[
      pw.Align(
        alignment: pw.Alignment.centerLeft,
        child: pw.Container(
          width: 54,
          height: 54,
          decoration: const pw.BoxDecoration(
            color: _gold,
            shape: pw.BoxShape.circle,
          ),
          alignment: pw.Alignment.center,
          child: pw.Text(
            r.initials,
            style: style(19, bold: true, color: PdfColor.fromInt(0xFF16233F)),
          ),
        ),
      ),
      pw.SizedBox(height: 16),
      pw.Text(
        r.displayName,
        style: style(21, bold: true, color: PdfColors.white, height: 1.2),
      ),
      if (r.headline.trim().isNotEmpty)
        pw.Padding(
          padding: const pw.EdgeInsets.only(top: 4),
          child: pw.Text(
            r.headline.trim(),
            style: style(11, bold: true, color: _gold),
          ),
        ),
      if (contacts.isNotEmpty) ...[
        heading('Contact', color: _gold),
        for (final c in contacts)
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 5),
            child: pw.Text(c, style: style(9.5, color: PdfColors.white)),
          ),
      ],
      if (r.skills.isNotEmpty) ...[
        heading('Skills', color: _gold),
        skillChips(onDark: true),
      ],
      if (languages.isNotEmpty) ...[
        heading('Languages', color: _gold),
        languagesBlock(color: PdfColors.white),
      ],
    ];
    final mainItems = <pw.Widget>[
      if (r.summary.trim().isNotEmpty) ...[
        heading('Profile'),
        pw.Text(r.summary.trim(), style: style(10.5, color: _body)),
      ],
      if (experience.isNotEmpty) ...[heading('Experience'), experienceBlock()],
      if (education.isNotEmpty) ...[heading('Education'), educationBlock()],
      if (projects.isNotEmpty) ...[heading('Projects'), projectsBlock()],
    ];
    return [
      pw.Partitions(
        children: [
          pw.Partition(
            width: 190,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < sidebarItems.length; i++)
                  pw.Container(
                    color: accent,
                    padding: pw.EdgeInsets.fromLTRB(
                      24,
                      i == 0 ? 36 : 0,
                      22,
                      i == sidebarItems.length - 1 ? 30 : 0,
                    ),
                    child: sidebarItems[i],
                  ),
              ],
            ),
          ),
          pw.Partition(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < mainItems.length; i++)
                  pw.Padding(
                    padding: pw.EdgeInsets.fromLTRB(
                      30,
                      i == 0 ? 16 : 0,
                      36,
                      i == mainItems.length - 1 ? 30 : 0,
                    ),
                    child: mainItems[i],
                  ),
              ],
            ),
          ),
        ],
      ),
    ];
  }

  List<pw.Widget> _minimal() => [
    pw.SizedBox(height: 14),
    pw.Text(r.displayName, style: style(30, bold: true, spacing: -0.4)),
    if (r.headline.trim().isNotEmpty)
      pw.Padding(
        padding: const pw.EdgeInsets.only(top: 4),
        child: pw.Text(r.headline.trim(), style: style(13, color: accent)),
      ),
    if (contacts.isNotEmpty)
      pw.Padding(
        padding: const pw.EdgeInsets.only(top: 10),
        child: pw.Text(contacts.join('   '), style: style(10, color: _muted)),
      ),
    pw.SizedBox(height: 18),
    pw.Container(height: 0.8, color: _line),
    ...sections(chips: false),
  ];

  List<pw.Widget> _creative() => [
    pw.Container(
      color: accent,
      padding: const pw.EdgeInsets.fromLTRB(44, 38, 44, 30),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            r.displayName.toUpperCase(),
            style: style(27, bold: true, color: PdfColors.white, spacing: 0.6),
          ),
          if (r.headline.trim().isNotEmpty)
            pw.Padding(
              padding: const pw.EdgeInsets.only(top: 5),
              child: pw.Text(
                r.headline.trim(),
                style: style(13, bold: true, color: PdfColors.white),
              ),
            ),
          if (contacts.isNotEmpty)
            pw.Padding(
              padding: const pw.EdgeInsets.only(top: 12),
              child: pw.Wrap(
                spacing: 18,
                runSpacing: 4,
                children: [
                  for (final c in contacts)
                    pw.Text(c, style: style(10, color: PdfColors.white)),
                ],
              ),
            ),
        ],
      ),
    ),
    pw.Padding(
      padding: const pw.EdgeInsets.fromLTRB(44, 6, 44, 36),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: sections(),
      ),
    ),
  ];

  List<pw.Widget> _academic() => [
    pw.Center(
      child: pw.Column(
        children: [
          pw.Text(r.displayName, style: style(25, bold: true)),
          if (r.headline.trim().isNotEmpty)
            pw.Text(r.headline.trim(), style: style(12.5, color: _muted)),
          if (contacts.isNotEmpty)
            pw.Padding(
              padding: const pw.EdgeInsets.only(top: 6),
              child: pw.Text(
                contacts.join('  |  '),
                style: style(10.5, color: _body),
                textAlign: pw.TextAlign.center,
              ),
            ),
        ],
      ),
    ),
    pw.SizedBox(height: 12),
    pw.Container(height: 2.2, color: accent),
    pw.SizedBox(height: 2),
    pw.Container(height: 0.8, color: accent),
    ...sections(educationFirst: true, chips: false),
  ];

  List<pw.Widget> _executive() => [
    pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(r.displayName, style: style(25, bold: true)),
              if (r.headline.trim().isNotEmpty)
                pw.Text(
                  r.headline.trim().toUpperCase(),
                  style: style(10.5, bold: true, color: accent, spacing: 1.4),
                ),
            ],
          ),
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            for (final c in contacts)
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 3),
                child: pw.Text(c, style: style(9.5, color: _muted)),
              ),
          ],
        ),
      ],
    ),
    pw.SizedBox(height: 14),
    if (r.summary.trim().isNotEmpty)
      pw.Container(
        padding: const pw.EdgeInsets.all(16),
        decoration: pw.BoxDecoration(
          color: accentSoft,
          border: pw.Border(left: pw.BorderSide(color: accent, width: 4)),
        ),
        child: pw.Text(r.summary.trim(), style: style(10.5, color: _body)),
      ),
    if (experience.isNotEmpty) ...[heading('Experience'), experienceBlock()],
    if (education.isNotEmpty) ...[heading('Education'), educationBlock()],
    if (r.skills.isNotEmpty) ...[heading('Core skills'), skillChips()],
    if (projects.isNotEmpty) ...[heading('Projects'), projectsBlock()],
    if (languages.isNotEmpty) ...[heading('Languages'), languagesBlock()],
  ];
}
