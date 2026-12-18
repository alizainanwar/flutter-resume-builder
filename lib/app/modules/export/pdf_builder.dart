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

  /// Middle-dot join whose dot can never start a wrapped line (the space
  /// before it is non-breaking), matching the on-screen Minimal template.
  static String dotted(Iterable<String> items) => items.join('\u00A0\u00B7 ');

  /// Long contact lines shrink a step so an email or website fits a narrow
  /// sidebar on one line instead of wrapping with an orphan ".com".
  static double contactSize(String value, double base) {
    final length = value.trim().length;
    if (length > 34) return base - 2.5;
    if (length > 27) return base - 1.5;
    if (length > 21) return base - 0.5;
    return base;
  }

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

  /// A section heading glued to the start of its first entry, so a heading
  /// never sits alone at the bottom of a page. Entries are lists of small
  /// chunks (header, then one chunk per bullet or paragraph piece), so even
  /// an entry taller than a page still breaks cleanly between chunks.
  List<pw.Widget> section(
    String title,
    List<List<pw.Widget>> entries, {
    PdfColor? color,
  }) {
    final widgets = <pw.Widget>[];
    var first = true;
    for (final entry in entries) {
      if (entry.isEmpty) continue;
      widgets.add(
        pw.Inseparable(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              if (first) heading(title, color: color),
              ...entry.take(2),
            ],
          ),
        ),
      );
      widgets.addAll(entry.skip(2));
      first = false;
    }
    return widgets;
  }

  /// Splits long text into sentence-sized chunks so page breaks can fall
  /// between them instead of inside one huge block.
  List<String> textChunks(String text) {
    final sentences = text
        .trim()
        .split(RegExp(r'(?<=[.!?])\s+'))
        .where((s) => s.isNotEmpty);
    final chunks = <String>[];
    var current = '';
    for (final sentence in sentences) {
      if (current.isNotEmpty && current.length + sentence.length > 240) {
        chunks.add(current);
        current = sentence;
      } else {
        current = current.isEmpty ? sentence : '$current $sentence';
      }
    }
    if (current.isNotEmpty) chunks.add(current);
    return chunks;
  }

  List<pw.Widget> bulletChunks(String text, {PdfColor color = _body}) {
    final widgets = <pw.Widget>[];
    for (final item in bullets(text)) {
      final chunks = textChunks(item);
      for (var i = 0; i < chunks.length; i++) {
        widgets.add(
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 2),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Padding(
                  padding: const pw.EdgeInsets.only(top: 5, right: 7),
                  child: i == 0
                      ? pw.Container(
                          width: 4,
                          height: 4,
                          decoration: pw.BoxDecoration(
                            color: accent,
                            shape: pw.BoxShape.circle,
                          ),
                        )
                      : pw.SizedBox(width: 4),
                ),
                pw.Expanded(
                  child: pw.Text(chunks[i], style: style(10.5, color: color)),
                ),
              ],
            ),
          ),
        );
      }
    }
    return widgets;
  }

  pw.Widget entryHeader(
    String title,
    String trailing,
    String subtitle, {
    PdfColor titleColor = _ink,
  }) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            child: pw.Text(
              title,
              style: style(12, bold: true, color: titleColor),
            ),
          ),
          if (trailing.isNotEmpty)
            pw.Text(trailing, style: style(10, bold: true, color: accent)),
        ],
      ),
      if (subtitle.isNotEmpty)
        pw.Text(subtitle, style: style(10.5, color: _muted)),
    ],
  );

  List<List<pw.Widget>> experienceEntries({PdfColor titleColor = _ink}) => [
    for (final e in experience)
      [
        entryHeader(
          e.role.trim(),
          dates(e.start, e.end),
          [
            e.company.trim(),
            e.location.trim(),
          ].where((s) => s.isNotEmpty).join('  |  '),
          titleColor: titleColor,
        ),
        ...bulletChunks(e.description),
        pw.SizedBox(height: 12),
      ],
  ];

  List<List<pw.Widget>> educationEntries() => [
    for (final e in education)
      [
        entryHeader(
          [
            e.degree.trim(),
            e.field.trim(),
          ].where((s) => s.isNotEmpty).join(', '),
          dates(e.start, e.end),
          e.school.trim(),
        ),
        for (final chunk in textChunks(e.details))
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 2),
            child: pw.Text(chunk, style: style(10.5, color: _body)),
          ),
        pw.SizedBox(height: 10),
      ],
  ];

  List<List<pw.Widget>> projectEntries() => [
    for (final p in projects)
      [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(
              child: pw.Text(p.name.trim(), style: style(12, bold: true)),
            ),
            if (p.link.trim().isNotEmpty)
              pw.Text(
                p.link.trim(),
                style: style(contactSize(p.link, 9.5), color: accent),
              ),
          ],
        ),
        for (final chunk in textChunks(p.description))
          pw.Text(chunk, style: style(10.5, color: _body)),
        if (p.tools.trim().isNotEmpty)
          pw.Text(p.tools.trim(), style: style(9.5, bold: true, color: _muted)),
        pw.SizedBox(height: 10),
      ],
  ];

  /// Skill chips in small groups, so a long skills list can break between
  /// groups instead of overflowing one huge wrap.
  List<pw.Widget> skillChipGroups({bool onDark = false}) => [
    for (var i = 0; i < r.skills.length; i += 6)
      pw.Padding(
        padding: pw.EdgeInsets.only(bottom: i + 6 < r.skills.length ? 6 : 0),
        child: pw.Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final s in r.skills.skip(i).take(6))
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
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
        ),
      ),
  ];

  List<List<pw.Widget>> languageEntries({PdfColor color = _body}) => [
    for (final l in languages)
      [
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
  ];

  /// The standard single-column sections, in template order.
  List<pw.Widget> sections({
    bool educationFirst = false,
    bool chips = true,
    bool dottedSkills = false,
  }) {
    final exp = section('Experience', experienceEntries());
    final edu = section('Education', educationEntries());
    return [
      if (r.summary.trim().isNotEmpty)
        ...section('Profile', [
          [
            for (final chunk in textChunks(r.summary))
              pw.Text(chunk, style: style(10.5, color: _body)),
          ],
        ]),
      ...(educationFirst ? [...edu, ...exp] : [...exp, ...edu]),
      if (r.skills.isNotEmpty)
        ...section('Skills', [
          if (chips)
            skillChipGroups()
          else
            [
              for (var i = 0; i < r.skills.length; i += 5)
                pw.Text(
                  dottedSkills
                      ? dotted(r.skills.skip(i).take(5))
                      : r.skills.skip(i).take(5).join(', '),
                  style: style(10.5, color: _body),
                ),
            ],
        ]),
      ...section('Projects', projectEntries()),
      ...section('Languages', languageEntries()),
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
      ...section('Contact', [
        for (final c in contacts)
          [
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 5),
              child: pw.Text(
                c,
                style: style(contactSize(c, 9.5), color: PdfColors.white),
              ),
            ),
          ],
      ], color: _gold),
      if (r.skills.isNotEmpty)
        ...section('Skills', [skillChipGroups(onDark: true)], color: _gold),
      ...section(
        'Languages',
        languageEntries(color: PdfColors.white),
        color: _gold,
      ),
    ];
    final mainItems = <pw.Widget>[
      if (r.summary.trim().isNotEmpty)
        ...section('Profile', [
          [
            for (final chunk in textChunks(r.summary))
              pw.Text(chunk, style: style(10.5, color: _body)),
          ],
        ]),
      ...section('Experience', experienceEntries()),
      ...section('Education', educationEntries()),
      ...section('Projects', projectEntries()),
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
        child: pw.Text(dotted(contacts), style: style(10, color: _muted)),
      ),
    pw.SizedBox(height: 18),
    pw.Container(height: 0.8, color: _line),
    ...sections(chips: false, dottedSkills: true),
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
                child: pw.Text(
                  c,
                  style: style(contactSize(c, 9.5), color: _muted),
                ),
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
    ...section('Experience', experienceEntries()),
    ...section('Education', educationEntries()),
    if (r.skills.isNotEmpty) ...section('Core skills', [skillChipGroups()]),
    ...section('Projects', projectEntries()),
    ...section('Languages', languageEntries()),
  ];
}
