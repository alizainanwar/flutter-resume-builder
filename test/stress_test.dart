import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resume_builder/app/data/models/resume.dart';
import 'package:resume_builder/app/data/sample_data.dart';
import 'package:resume_builder/app/modules/export/pdf_builder.dart';
import 'package:resume_builder/app/modules/templates/cv_templates.dart';
import 'package:resume_builder/app/modules/templates/template_catalog.dart';

/// A deliberately awkward dummy CV: long email and website, long job
/// titles, many skills and four experience entries, so every template and
/// its PDF has to wrap and paginate cleanly. Dummy details only.
ResumeData longResume() {
  final r = sampleResume();
  r.fullName = 'Alexandra Featherstonehaugh-Williams';
  r.headline = 'Principal Product Designer and Design Systems Lead';
  r.email = 'alexandra.featherstonehaugh@example.com';
  r.website = 'alexandra-featherstonehaugh.example.com';
  r.summary =
      'Product designer with twelve years of experience leading design '
      'systems, research and delivery across fintech, health and retail. '
      'Known for calm interfaces, honest metrics and mentoring designers '
      'from first sketch to shipped product, with a portfolio of work '
      'used by millions of people every single day.';
  r.skills = [
    'UX Research',
    'Interaction Design',
    'Design Systems',
    'Prototyping',
    'Accessibility Audits',
    'Motion Design',
    'Usability Testing',
    'Information Architecture',
    'Visual Design',
    'Design Tokens',
    'Workshop Facilitation',
    'Stakeholder Management',
  ];
  r.experience = [
    for (var i = 0; i < 4; i++)
      Experience(
        role: 'Senior Principal Product Designer, Platform and Growth',
        company: 'Northwind Studio International',
        location: 'Springfield',
        start: '${2024 - i * 3}',
        end: i == 0 ? 'Present' : '${2027 - i * 3}',
        description:
            'Led a team of eight designers rebuilding the core dashboard '
            'used by forty thousand teams every day.\n'
            'Cut onboarding drop-off by thirty-two percent with a '
            'redesigned first-run flow and clearer empty states.\n'
            'Built the design system adopted by twelve product squads, '
            'with tokens, documentation and accessibility checks.',
      ),
  ];
  r.projects = [
    for (var i = 0; i < 3; i++)
      Project(
        name: 'Calm Inbox Triage and Focus Assistant',
        link: 'calm-inbox-triage.example.com',
        description:
            'A triage tool that groups email by intent instead of time, '
            'with keyboard-first review and a daily digest.',
        tools: 'Figma, Flutter, Dart',
      ),
  ];
  return r;
}

int pdfPageCount(List<int> bytes) {
  final text = latin1.decode(bytes, allowInvalid: true);
  return RegExp(r'/Type\s*/Page[^s]').allMatches(text).length;
}

void main() {
  group('long CV stress test', () {
    for (final t in templateCatalog) {
      testWidgets('${t.name} renders a long CV without overflow', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: CvTemplateView(
                  resume: longResume(),
                  templateId: t.id,
                  width: 595,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      test('${t.name} PDF builds and paginates a long CV', () async {
        final bytes = await buildResumePdf(longResume(), templateId: t.id);
        expect(bytes.length, greaterThan(1000));
        expect(latin1.decode(bytes.take(4).toList()), '%PDF');
        expect(
          pdfPageCount(bytes),
          greaterThanOrEqualTo(2),
          reason: 'a long CV should flow onto extra pages, not clip',
        );
      });
    }
  });

  test('PDF survives one entry taller than a page', () async {
    final r = longResume();
    r.summary = List.filled(
      40,
      'A long summary sentence about design leadership and delivery.',
    ).join(' ');
    r.experience = [
      Experience(
        role: 'Lead Designer',
        company: 'Acme Labs',
        start: '2020',
        end: 'Present',
        description: List.filled(
          80,
          'Delivered a very large programme of work with many details.',
        ).join('\n'),
      ),
    ];
    for (final t in templateCatalog) {
      final bytes = await buildResumePdf(r, templateId: t.id);
      expect(bytes.length, greaterThan(1000), reason: t.name);
      expect(pdfPageCount(bytes), greaterThanOrEqualTo(2), reason: t.name);
    }
  });

  group('wrapping fixes', () {
    testWidgets('Modern sidebar keeps the email domain together', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: CvTemplateView(
                resume: sampleResume(),
                templateId: 'modern',
                width: 595,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final texts = tester
          .widgetList<Text>(find.byType(Text))
          .map((w) => w.data ?? '')
          .toList();
      final email = texts.firstWhere(
        (s) => s.contains('avery') && s.contains('@'),
      );
      // Break opportunity before the @, never after a dot, so ".com" can
      // never sit alone on a line.
      expect(email, contains('\u200B@'));
      expect(email, isNot(contains('.\u200B')));
      expect(
        email.replaceAll(RegExp('[\u200B\u2060]'), ''),
        'jordan.avery@example.com',
      );
    });

    testWidgets('Minimal skills never start a line with the dot', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: CvTemplateView(
                resume: longResume(),
                templateId: 'minimal',
                width: 595,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final texts = tester
          .widgetList<Text>(find.byType(Text))
          .map((w) => w.data ?? '')
          .toList();
      final skills = texts.firstWhere((s) => s.contains('UX Research'));
      // Every separator is glued to the skill before it with a
      // non-breaking space, so wrapping can only break after the dot.
      expect(skills, contains('\u00A0\u00B7 '));
      expect(skills, isNot(contains(' \u00B7')));
    });
  });
}
