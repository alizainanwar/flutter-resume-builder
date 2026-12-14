import 'package:flutter/material.dart';
import '../../data/models/resume.dart';
import '../../theme/app_theme.dart';

/// Renders a CV in one of the gallery templates.
///
/// The page is designed at A4 width (595pt) and scaled to [width], so the
/// same widget works as a gallery thumbnail and as a full-screen preview.
/// Flat solid colours only — no gradients.
class CvTemplateView extends StatelessWidget {
  const CvTemplateView({
    super.key,
    required this.resume,
    required this.templateId,
    required this.width,
  });

  final ResumeData resume;
  final String templateId;
  final double width;

  @override
  Widget build(BuildContext context) {
    final cv = _Cv(resume, width / 595);
    return SizedBox(
      width: width,
      child: switch (templateId) {
        'ats' => _AtsTemplate(cv),
        'europass' => _EuropassTemplate(cv),
        _ => _ModernTemplate(cv),
      },
    );
  }
}

/// Small live thumbnail of a template, cropped to an A4-ish ratio.
class CvThumbnail extends StatelessWidget {
  const CvThumbnail({
    super.key,
    required this.resume,
    required this.templateId,
  });

  final ResumeData resume;
  final String templateId;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 595 / 842,
      child: ClipRect(
        child: FittedBox(
          fit: BoxFit.fitWidth,
          alignment: Alignment.topCenter,
          child: CvTemplateView(
            resume: resume,
            templateId: templateId,
            width: 595,
          ),
        ),
      ),
    );
  }
}

/// Shared bits every template needs, sized by the page scale [s].
class _Cv {
  _Cv(this.r, this.s);
  final ResumeData r;
  final double s;

  Color get accent => Color(r.accentColor);

  List<(IconData, String)> get contacts => [
    (Icons.mail_rounded, r.email),
    (Icons.call_rounded, r.phone),
    (Icons.place_rounded, r.city),
    (Icons.link_rounded, r.website),
  ].where((c) => c.$2.trim().isNotEmpty).toList();

  List<Experience> get experience =>
      r.experience.where((e) => e.role.trim().isNotEmpty).toList();
  List<Education> get education =>
      r.education.where((e) => e.school.trim().isNotEmpty).toList();
  List<Project> get projects =>
      r.projects.where((p) => p.name.trim().isNotEmpty).toList();
  List<LanguageItem> get languages =>
      r.languages.where((l) => l.name.trim().isNotEmpty).toList();

  /// Lets long emails/URLs wrap inside narrow columns.
  static String breakable(String value) => value
      .replaceAll('@', '@\u200B')
      .replaceAll('.', '.\u200B')
      .replaceAll('/', '/\u200B');

  static String dates(String start, String end) {
    final a = start.trim(), b = end.trim();
    if (a.isEmpty) return b;
    if (b.isEmpty) return a;
    return '$a – $b';
  }

  static List<String> bullets(String text) => text
      .split('\n')
      .map((e) => e.trim().replaceFirst(RegExp(r'^[-•]\s*'), ''))
      .where((e) => e.isNotEmpty)
      .toList();

  TextStyle text(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.ink,
    double height = 1.45,
    double spacing = 0,
  }) => TextStyle(
    fontSize: size * s * r.fontScale,
    fontWeight: weight,
    color: color,
    height: height,
    letterSpacing: spacing * s,
  );
}

Widget _bulletList(_Cv cv, String text, {Color color = AppColors.ink}) {
  final items = _Cv.bullets(text);
  if (items.isEmpty) return const SizedBox.shrink();
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final item in items)
        Padding(
          padding: EdgeInsets.only(top: 3 * cv.s),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: 7 * cv.s, right: 8 * cv.s),
                child: Container(
                  width: 4.5 * cv.s,
                  height: 4.5 * cv.s,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.55),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Expanded(
                child: Text(item, style: cv.text(12.5, color: color)),
              ),
            ],
          ),
        ),
    ],
  );
}

// ---------------------------------------------------------------------------
// ATS Classic — single column, plain headings, nothing a parser can choke on.
// ---------------------------------------------------------------------------
class _AtsTemplate extends StatelessWidget {
  const _AtsTemplate(this.cv);
  final _Cv cv;

  @override
  Widget build(BuildContext context) {
    final r = cv.r, s = cv.s;
    return Container(
      color: Colors.white,
      constraints: BoxConstraints(minHeight: 842 * s),
      padding: EdgeInsets.fromLTRB(52 * s, 46 * s, 52 * s, 46 * s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text(
              r.displayName.toUpperCase(),
              textAlign: TextAlign.center,
              style: cv.text(27, weight: FontWeight.w800, spacing: 1.2),
            ),
          ),
          if (r.headline.trim().isNotEmpty) ...[
            SizedBox(height: 6 * s),
            Center(
              child: Text(
                r.headline.trim(),
                textAlign: TextAlign.center,
                style: cv.text(14, color: AppColors.muted),
              ),
            ),
          ],
          if (cv.contacts.isNotEmpty) ...[
            SizedBox(height: 10 * s),
            Center(
              child: Text(
                cv.contacts.map((c) => c.$2.trim()).join('  |  '),
                textAlign: TextAlign.center,
                style: cv.text(12, color: AppColors.muted),
              ),
            ),
          ],
          if (r.summary.trim().isNotEmpty) ...[
            _heading('Professional Summary'),
            Text(r.summary.trim(), style: cv.text(12.5)),
          ],
          if (cv.experience.isNotEmpty) ...[
            _heading('Work Experience'),
            for (final e in cv.experience) ...[
              _entryHeader(
                e.role.trim(),
                _Cv.dates(e.start, e.end),
                [
                  e.company.trim(),
                  e.location.trim(),
                ].where((x) => x.isNotEmpty).join(', '),
              ),
              _bulletList(cv, e.description),
              SizedBox(height: 12 * s),
            ],
          ],
          if (cv.education.isNotEmpty) ...[
            _heading('Education'),
            for (final e in cv.education) ...[
              _entryHeader(
                [
                  e.degree.trim(),
                  e.field.trim(),
                ].where((x) => x.isNotEmpty).join(', '),
                _Cv.dates(e.start, e.end),
                e.school.trim(),
              ),
              if (e.details.trim().isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(top: 3 * s),
                  child: Text(e.details.trim(), style: cv.text(12.5)),
                ),
              SizedBox(height: 12 * s),
            ],
          ],
          if (r.skills.isNotEmpty) ...[
            _heading('Skills'),
            Text(r.skills.join(', '), style: cv.text(12.5)),
          ],
          if (cv.projects.isNotEmpty) ...[
            _heading('Projects'),
            for (final p in cv.projects) ...[
              _entryHeader(p.name.trim(), p.link.trim(), p.tools.trim()),
              if (p.description.trim().isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(top: 3 * s),
                  child: Text(p.description.trim(), style: cv.text(12.5)),
                ),
              SizedBox(height: 12 * s),
            ],
          ],
          if (cv.languages.isNotEmpty) ...[
            _heading('Languages'),
            Text(
              cv.languages.map((l) => '${l.name} (${l.level})').join(', '),
              style: cv.text(12.5),
            ),
          ],
        ],
      ),
    );
  }

  Widget _heading(String title) {
    final s = cv.s;
    return Padding(
      padding: EdgeInsets.only(top: 24 * s, bottom: 10 * s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: cv.text(13.5, weight: FontWeight.w800, spacing: 1.6),
          ),
          SizedBox(height: 6 * s),
          Container(height: 1.6 * s, color: AppColors.ink),
        ],
      ),
    );
  }

  Widget _entryHeader(String title, String trailing, String subtitle) {
    final s = cv.s;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(title, style: cv.text(13.5, weight: FontWeight.w700)),
            ),
            if (trailing.isNotEmpty) ...[
              SizedBox(width: 12 * s),
              Text(trailing, style: cv.text(12, color: AppColors.muted)),
            ],
          ],
        ),
        if (subtitle.isNotEmpty)
          Text(
            subtitle,
            style: cv.text(
              12.5,
              color: AppColors.muted,
              weight: FontWeight.w600,
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Europass — EU blue, dated two-column entries, language levels.
// ---------------------------------------------------------------------------
class _EuropassTemplate extends StatelessWidget {
  const _EuropassTemplate(this.cv);
  final _Cv cv;

  static const _blue = Color(0xFF0B3D91);
  static const _blueSoft = Color(0xFFE8EEF9);

  @override
  Widget build(BuildContext context) {
    final r = cv.r, s = cv.s;
    return Container(
      color: Colors.white,
      constraints: BoxConstraints(minHeight: 842 * s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(height: 10 * s, color: _blue),
          Padding(
            padding: EdgeInsets.fromLTRB(48 * s, 34 * s, 48 * s, 40 * s),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12 * s,
                        vertical: 6 * s,
                      ),
                      decoration: BoxDecoration(
                        color: _blue,
                        borderRadius: BorderRadius.circular(6 * s),
                      ),
                      child: Text(
                        'europass',
                        style: cv.text(
                          13,
                          weight: FontWeight.w800,
                          color: Colors.white,
                          spacing: 0.4,
                        ),
                      ),
                    ),
                    SizedBox(width: 14 * s),
                    Expanded(
                      child: Text(
                        'CURRICULUM VITAE',
                        style: cv.text(
                          12,
                          weight: FontWeight.w700,
                          color: _blue,
                          spacing: 2.4,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 26 * s),
                Text(
                  r.displayName,
                  style: cv.text(30, weight: FontWeight.w800, color: _blue),
                ),
                if (r.headline.trim().isNotEmpty) ...[
                  SizedBox(height: 4 * s),
                  Text(
                    r.headline.trim(),
                    style: cv.text(14.5, color: AppColors.muted),
                  ),
                ],
                if (cv.contacts.isNotEmpty) ...[
                  SizedBox(height: 18 * s),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 18 * s,
                      vertical: 14 * s,
                    ),
                    decoration: BoxDecoration(
                      color: _blueSoft,
                      borderRadius: BorderRadius.circular(12 * s),
                    ),
                    child: Wrap(
                      spacing: 26 * s,
                      runSpacing: 8 * s,
                      children: [
                        for (final c in cv.contacts)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(c.$1, size: 14 * s, color: _blue),
                              SizedBox(width: 7 * s),
                              Text(
                                _Cv.breakable(c.$2.trim()),
                                style: cv.text(12.5),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
                if (r.summary.trim().isNotEmpty) ...[
                  _heading('About me'),
                  Text(r.summary.trim(), style: cv.text(12.5)),
                ],
                if (cv.experience.isNotEmpty) ...[
                  _heading('Work experience'),
                  for (final e in cv.experience)
                    _dated(
                      _Cv.dates(e.start, e.end),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            e.role.trim(),
                            style: cv.text(14, weight: FontWeight.w700),
                          ),
                          Text(
                            [
                              e.company.trim(),
                              e.location.trim(),
                            ].where((x) => x.isNotEmpty).join(' — '),
                            style: cv.text(
                              12.5,
                              color: _blue,
                              weight: FontWeight.w600,
                            ),
                          ),
                          _bulletList(cv, e.description),
                        ],
                      ),
                    ),
                ],
                if (cv.education.isNotEmpty) ...[
                  _heading('Education and training'),
                  for (final e in cv.education)
                    _dated(
                      _Cv.dates(e.start, e.end),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            [
                              e.degree.trim(),
                              e.field.trim(),
                            ].where((x) => x.isNotEmpty).join(', '),
                            style: cv.text(14, weight: FontWeight.w700),
                          ),
                          Text(
                            e.school.trim(),
                            style: cv.text(
                              12.5,
                              color: _blue,
                              weight: FontWeight.w600,
                            ),
                          ),
                          if (e.details.trim().isNotEmpty)
                            Padding(
                              padding: EdgeInsets.only(top: 3 * s),
                              child: Text(
                                e.details.trim(),
                                style: cv.text(12.5),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
                if (r.skills.isNotEmpty) ...[
                  _heading('Skills'),
                  Wrap(
                    spacing: 8 * s,
                    runSpacing: 8 * s,
                    children: [
                      for (final skill in r.skills)
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12 * s,
                            vertical: 6 * s,
                          ),
                          decoration: BoxDecoration(
                            color: _blueSoft,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            skill,
                            style: cv.text(
                              12,
                              weight: FontWeight.w600,
                              color: _blue,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
                if (cv.projects.isNotEmpty) ...[
                  _heading('Projects'),
                  for (final p in cv.projects)
                    _dated(
                      p.tools.trim(),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.name.trim(),
                            style: cv.text(14, weight: FontWeight.w700),
                          ),
                          if (p.link.trim().isNotEmpty)
                            Text(
                              p.link.trim(),
                              style: cv.text(
                                12,
                                color: _blue,
                                weight: FontWeight.w600,
                              ),
                            ),
                          if (p.description.trim().isNotEmpty)
                            Padding(
                              padding: EdgeInsets.only(top: 3 * s),
                              child: Text(
                                p.description.trim(),
                                style: cv.text(12.5),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
                if (cv.languages.isNotEmpty) ...[
                  _heading('Language skills'),
                  for (final l in cv.languages)
                    Padding(
                      padding: EdgeInsets.only(bottom: 8 * s),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 150 * s,
                            child: Text(
                              l.name.trim(),
                              style: cv.text(13, weight: FontWeight.w700),
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12 * s,
                              vertical: 5 * s,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(color: _blue, width: 1.2 * s),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              l.level,
                              style: cv.text(
                                11.5,
                                weight: FontWeight.w700,
                                color: _blue,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _heading(String title) {
    final s = cv.s;
    return Padding(
      padding: EdgeInsets.only(top: 28 * s, bottom: 14 * s),
      child: Row(
        children: [
          Text(
            title.toUpperCase(),
            style: cv.text(
              13.5,
              weight: FontWeight.w800,
              color: _blue,
              spacing: 1.8,
            ),
          ),
          SizedBox(width: 14 * s),
          Expanded(
            child: Container(height: 1.4 * s, color: _blueSoft),
          ),
        ],
      ),
    );
  }

  Widget _dated(String date, Widget content) {
    final s = cv.s;
    return Padding(
      padding: EdgeInsets.only(bottom: 18 * s),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118 * s,
            child: Text(
              date,
              style: cv.text(12, weight: FontWeight.w700, color: _blue),
            ),
          ),
          SizedBox(width: 18 * s),
          Expanded(child: content),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Modern — navy sidebar with contact/skills, timeline experience.
// ---------------------------------------------------------------------------
class _ModernTemplate extends StatelessWidget {
  const _ModernTemplate(this.cv);
  final _Cv cv;

  @override
  Widget build(BuildContext context) {
    final s = cv.s;
    return Container(
      color: Colors.white,
      constraints: BoxConstraints(minHeight: 842 * s),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(width: 205 * s, child: _sidebar()),
            Expanded(child: _main()),
          ],
        ),
      ),
    );
  }

  Widget _sidebar() {
    final r = cv.r, s = cv.s;
    const white = Colors.white;
    final soft = white.withValues(alpha: 0.72);
    return Container(
      color: cv.accent,
      padding: EdgeInsets.fromLTRB(26 * s, 40 * s, 24 * s, 36 * s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 76 * s,
            height: 76 * s,
            decoration: BoxDecoration(
              color: AppColors.gold,
              shape: BoxShape.circle,
              border: Border.all(color: white, width: 3 * s),
            ),
            alignment: Alignment.center,
            child: Text(
              r.initials,
              style: cv.text(26, weight: FontWeight.w800, color: cv.accent),
            ),
          ),
          if (cv.contacts.isNotEmpty) ...[
            _sideHeading('Contact'),
            for (final c in cv.contacts)
              Padding(
                padding: EdgeInsets.only(bottom: 12 * s),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(c.$1, size: 15 * s, color: AppColors.gold),
                    SizedBox(width: 10 * s),
                    Expanded(
                      child: Text(c.$2.trim(), style: cv.text(12, color: soft)),
                    ),
                  ],
                ),
              ),
          ],
          if (r.skills.isNotEmpty) ...[
            _sideHeading('Skills'),
            Wrap(
              spacing: 7 * s,
              runSpacing: 7 * s,
              children: [
                for (final skill in r.skills)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 11 * s,
                      vertical: 6 * s,
                    ),
                    decoration: BoxDecoration(
                      color: white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      skill,
                      style: cv.text(
                        11.5,
                        weight: FontWeight.w600,
                        color: white,
                      ),
                    ),
                  ),
              ],
            ),
          ],
          if (cv.languages.isNotEmpty) ...[
            _sideHeading('Languages'),
            for (final l in cv.languages)
              Padding(
                padding: EdgeInsets.only(bottom: 10 * s),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.name.trim(),
                      style: cv.text(
                        12.5,
                        weight: FontWeight.w600,
                        color: white,
                      ),
                    ),
                    Text(l.level, style: cv.text(11.5, color: soft)),
                  ],
                ),
              ),
          ],
          if (cv.education.isNotEmpty) ...[
            _sideHeading('Education'),
            for (final e in cv.education)
              Padding(
                padding: EdgeInsets.only(bottom: 16 * s),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      [
                        e.degree.trim(),
                        e.field.trim(),
                      ].where((x) => x.isNotEmpty).join(', '),
                      style: cv.text(13, weight: FontWeight.w700, color: white),
                    ),
                    SizedBox(height: 2 * s),
                    Text(e.school.trim(), style: cv.text(12, color: soft)),
                    Text(
                      _Cv.dates(e.start, e.end),
                      style: cv.text(
                        11.5,
                        weight: FontWeight.w700,
                        color: AppColors.gold,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _sideHeading(String title) {
    final s = cv.s;
    return Padding(
      padding: EdgeInsets.only(top: 32 * s, bottom: 14 * s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: cv.text(
              12.5,
              weight: FontWeight.w800,
              color: Colors.white,
              spacing: 2,
            ),
          ),
          SizedBox(height: 8 * s),
          Container(width: 34 * s, height: 3 * s, color: AppColors.gold),
        ],
      ),
    );
  }

  Widget _main() {
    final r = cv.r, s = cv.s;
    return Padding(
      padding: EdgeInsets.fromLTRB(36 * s, 44 * s, 36 * s, 40 * s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            r.displayName,
            style: cv.text(32, weight: FontWeight.w800, height: 1.12),
          ),
          if (r.headline.trim().isNotEmpty) ...[
            SizedBox(height: 8 * s),
            Text(
              r.headline.trim().toUpperCase(),
              style: cv.text(
                13,
                weight: FontWeight.w800,
                color: AppColors.gold,
                spacing: 2.2,
              ),
            ),
          ],
          SizedBox(height: 18 * s),
          Container(width: 56 * s, height: 4 * s, color: cv.accent),
          if (r.summary.trim().isNotEmpty) ...[
            _mainHeading('Profile'),
            Text(
              r.summary.trim(),
              style: cv.text(12.5, color: const Color(0xFF3D465E)),
            ),
          ],
          if (cv.experience.isNotEmpty) ...[
            _mainHeading('Experience'),
            for (var i = 0; i < cv.experience.length; i++)
              _timelineEntry(
                cv.experience[i],
                last: i == cv.experience.length - 1,
              ),
          ],
          if (cv.projects.isNotEmpty) ...[
            _mainHeading('Projects'),
            for (final p in cv.projects)
              Padding(
                padding: EdgeInsets.only(bottom: 16 * s),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            p.name.trim(),
                            style: cv.text(14, weight: FontWeight.w700),
                          ),
                        ),
                        if (p.tools.trim().isNotEmpty)
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10 * s,
                              vertical: 4 * s,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.goldSoft,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              p.tools.trim(),
                              style: cv.text(
                                11,
                                weight: FontWeight.w700,
                                color: const Color(0xFF8A6D14),
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (p.link.trim().isNotEmpty)
                      Text(
                        p.link.trim(),
                        style: cv.text(
                          12,
                          weight: FontWeight.w600,
                          color: AppColors.blue,
                        ),
                      ),
                    if (p.description.trim().isNotEmpty)
                      Padding(
                        padding: EdgeInsets.only(top: 4 * s),
                        child: Text(
                          p.description.trim(),
                          style: cv.text(12.5, color: const Color(0xFF3D465E)),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _mainHeading(String title) {
    final s = cv.s;
    return Padding(
      padding: EdgeInsets.only(top: 30 * s, bottom: 14 * s),
      child: Row(
        children: [
          Text(
            title.toUpperCase(),
            style: cv.text(13.5, weight: FontWeight.w800, spacing: 2),
          ),
          SizedBox(width: 14 * s),
          Expanded(
            child: Container(height: 1.4 * s, color: AppColors.line),
          ),
        ],
      ),
    );
  }

  Widget _timelineEntry(Experience e, {required bool last}) {
    final s = cv.s;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 13 * s,
                height: 13 * s,
                decoration: BoxDecoration(
                  color: AppColors.gold,
                  shape: BoxShape.circle,
                  border: Border.all(color: cv.accent, width: 3 * s),
                ),
              ),
              if (!last)
                Expanded(
                  child: Container(width: 2 * s, color: AppColors.line),
                ),
            ],
          ),
          SizedBox(width: 16 * s),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 22 * s),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          e.role.trim(),
                          style: cv.text(14.5, weight: FontWeight.w700),
                        ),
                      ),
                      SizedBox(width: 10 * s),
                      Text(
                        _Cv.dates(e.start, e.end),
                        style: cv.text(
                          11.5,
                          weight: FontWeight.w700,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    [
                      e.company.trim(),
                      e.location.trim(),
                    ].where((x) => x.isNotEmpty).join(' · '),
                    style: cv.text(
                      12.5,
                      weight: FontWeight.w700,
                      color: AppColors.gold,
                    ),
                  ),
                  _bulletList(
                    cv,
                    e.description,
                    color: const Color(0xFF3D465E),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
