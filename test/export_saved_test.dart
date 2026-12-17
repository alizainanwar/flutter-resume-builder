import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:resume_builder/app/data/models/resume.dart';
import 'package:resume_builder/app/data/resume_controller.dart';
import 'package:resume_builder/app/data/sample_data.dart';
import 'package:resume_builder/app/modules/export/pdf_builder.dart';
import 'package:resume_builder/app/modules/saved/saved_view.dart';
import 'package:resume_builder/app/modules/templates/template_catalog.dart';
import 'package:resume_builder/app/theme/app_theme.dart';

void main() {
  group('pdf export', () {
    for (final t in templateCatalog) {
      test('${t.name} builds a real PDF', () async {
        final bytes = await buildResumePdf(sampleResume(), templateId: t.id);
        expect(bytes.length, greaterThan(2000));
        expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
      });
    }

    test('accent colour and font size carry into the PDF', () async {
      final plain = sampleResume();
      final styled = sampleResume()
        ..accentColor = 0xFFC2437E
        ..fontScale = 1.1;
      final a = await buildResumePdf(plain, templateId: 'modern');
      final b = await buildResumePdf(styled, templateId: 'modern');
      expect(b, isNot(equals(a)));
    });

    test('long CV flows onto more pages instead of breaking', () async {
      final long = sampleResume();
      for (var i = 0; i < 8; i++) {
        long.experience.add(
          Experience(
            role: 'Role $i',
            company: 'Company $i',
            start: '2010',
            end: '2012',
            description: 'Did important work.\nShipped many things.',
          ),
        );
      }
      for (final id in ['ats', 'modern', 'creative']) {
        final bytes = await buildResumePdf(long, templateId: id);
        expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
      }
    });

    test('empty CV still exports', () async {
      final bytes = await buildResumePdf(ResumeData(), templateId: 'modern');
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    });

    test('file name is a safe slug', () {
      expect(pdfFileName(sampleResume()), 'jordan-avery-cv.pdf');
      expect(
        pdfFileName(ResumeData(fullName: '  A/B  Test! ')),
        'a-b-test-cv.pdf',
      );
      expect(pdfFileName(ResumeData(title: 'My CV')), 'my-cv-cv.pdf');
    });
  });

  group('saved CVs', () {
    setUpAll(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final dir = await Directory.systemTemp.createTemp('resume_saved_test');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (call) async => dir.path,
          );
      await GetStorage.init();
    });

    ResumeController freshController() {
      GetStorage().erase();
      final c = ResumeController();
      c.onInit();
      return c;
    }

    test('create, duplicate, rename and delete keep storage in sync', () {
      final c = freshController();
      c.active.fullName = 'Jordan Avery';
      c.save();

      c.createResume();
      expect(c.resumes, hasLength(2));
      expect(c.active.title, 'CV 2');

      c.duplicate(c.resumes.last.id);
      expect(c.resumes, hasLength(3));
      expect(c.active.title, 'My CV copy');
      expect(c.active.fullName, 'Jordan Avery');

      c.rename(c.active.id, '  Designer CV  ');
      expect(c.active.title, 'Designer CV');
      c.rename(c.active.id, '   ');
      expect(c.active.title, 'Designer CV');

      final stored =
          jsonDecode(GetStorage().read<String>('resumes_v1')!) as List;
      expect(stored, hasLength(3));

      c.delete(c.active.id);
      expect(c.resumes, hasLength(2));
      c.delete(c.resumes.first.id);
      c.delete(c.resumes.first.id);
      expect(c.resumes, hasLength(1));
    });

    test('edited label reads naturally', () {
      expect(editedLabel(DateTime.now()), 'Edited today');
      expect(
        editedLabel(DateTime.now().subtract(const Duration(days: 1))),
        'Edited yesterday',
      );
      expect(
        editedLabel(DateTime.now().subtract(const Duration(days: 3))),
        'Edited 3 days ago',
      );
    });

    for (final size in [
      const Size(320, 568),
      const Size(360, 640),
      const Size(390, 844),
      const Size(1280, 800),
    ]) {
      testWidgets('saved list renders without overflow at $size', (
        tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final c = freshController();
        c.resumes.assignAll([sampleResume(), ResumeData(title: 'Second CV')]);
        c.activeId.value = c.resumes.first.id;
        Get.put<ResumeController>(c, permanent: true);
        addTearDown(() => Get.delete<ResumeController>(force: true));
        await tester.pumpWidget(
          GetMaterialApp(theme: buildAppTheme(), home: const SavedView()),
        );
        await tester.pumpAndSettle();
        expect(find.text('My CVs'), findsOneWidget);
        expect(find.text('Export PDF'), findsWidgets);
        expect(find.text('Sample CV'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
