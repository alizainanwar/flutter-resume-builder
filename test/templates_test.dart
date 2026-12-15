import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:resume_builder/app/data/resume_controller.dart';
import 'package:resume_builder/app/data/sample_data.dart';
import 'package:resume_builder/app/modules/templates/cv_templates.dart';
import 'package:resume_builder/app/modules/templates/template_catalog.dart';
import 'package:resume_builder/app/modules/templates/templates_controller.dart';
import 'package:resume_builder/app/modules/templates/templates_view.dart';
import 'package:resume_builder/app/theme/app_theme.dart';
import 'package:flutter/material.dart';

void main() {
  group('cv templates', () {
    for (final t in templateCatalog) {
      testWidgets('${t.name} renders the sample CV', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: CvTemplateView(
                  resume: sampleResume(),
                  templateId: t.id,
                  width: 595,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Jordan Avery').evaluate().length +
              find.textContaining('JORDAN AVERY').evaluate().length,
          greaterThan(0),
        );
        expect(find.textContaining('Northwind Studio'), findsWidgets);
        expect(tester.takeException(), isNull);
      });

      testWidgets('${t.name} thumbnail renders small', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 140,
                child: CvThumbnail(resume: sampleResume(), templateId: t.id),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }

    test('catalog covers every standard CV format', () {
      expect(
        templateCatalog.map((t) => t.id),
        containsAll([
          'ats',
          'europass',
          'modern',
          'minimal',
          'creative',
          'academic',
          'executive',
        ]),
      );
      expect(templateCatalog.length, 7);
      expect(templateById('unknown').id, 'modern');
      expect(accentPalette.length, greaterThanOrEqualTo(8));
      expect(fontSizeOptions.map((o) => o.$2), contains(1.0));
    });
  });

  group('gallery and preview', () {
    setUpAll(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final dir = await Directory.systemTemp.createTemp('resume_templates');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (call) async => dir.path,
          );
      await GetStorage.init();
    });

    setUp(() {
      Get.put(ResumeController(), permanent: true);
      Get.put(TemplatesController('modern'));
    });

    tearDown(() async {
      await Get.delete<TemplatesController>(force: true);
      await Get.delete<ResumeController>(force: true);
    });

    for (final size in [
      const Size(320, 568),
      const Size(360, 640),
      const Size(390, 844),
      const Size(1280, 800),
    ]) {
      testWidgets('gallery renders without overflow at $size', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          GetMaterialApp(theme: buildAppTheme(), home: const TemplatesView()),
        );
        await tester.pumpAndSettle();
        expect(find.text('Pick a look you love'), findsOneWidget);
        for (final name in [
          'ATS Classic',
          'Europass',
          'Modern',
          'Minimal',
          'Creative',
          'Academic',
          'Executive',
        ]) {
          expect(
            find.text(name, skipOffstage: false),
            findsWidgets,
            reason: '$name card should be in the gallery',
          );
        }
        expect(tester.takeException(), isNull);
      });

      testWidgets('preview renders without overflow at $size', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          GetMaterialApp(
            theme: buildAppTheme(),
            home: const TemplatePreviewView(),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.textContaining('template').evaluate().length +
              find.text('Template in use').evaluate().length,
          greaterThan(0),
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('switching and applying a template persists the choice', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        GetMaterialApp(
          theme: buildAppTheme(),
          home: const TemplatePreviewView(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Europass').first);
      await tester.pumpAndSettle();
      expect(find.textContaining('CURRICULUM VITAE'), findsOneWidget);
      await tester.tap(find.text('Use this template'));
      await tester.pumpAndSettle();
      expect(Get.find<ResumeController>().active.templateId, 'europass');
      expect(find.text('Template in use'), findsOneWidget);
      Get.closeCurrentSnackbar();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('accent colour and font size customise and persist', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        GetMaterialApp(
          theme: buildAppTheme(),
          home: const TemplatePreviewView(),
        ),
      );
      await tester.pumpAndSettle();

      final controller = Get.find<TemplatesController>();
      final resumes = Get.find<ResumeController>();
      expect(controller.isCustomised, isFalse);

      final pageScroll = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('accent-Teal')),
        300,
        scrollable: pageScroll,
      );
      await tester.ensureVisible(find.byKey(const ValueKey('accent-Teal')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('accent-Teal')));
      await tester.pumpAndSettle();
      expect(controller.accent.value, AppColors.teal.toARGB32());
      expect(resumes.active.accentColor, AppColors.teal.toARGB32());
      expect(controller.previewResume.accentColor, AppColors.teal.toARGB32());
      expect(find.text('Reset'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Large'),
        200,
        scrollable: pageScroll,
      );
      await tester.ensureVisible(find.text('Large'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Large'));
      await tester.pumpAndSettle();
      expect(controller.fontScale.value, 1.1);
      expect(resumes.active.fontScale, 1.1);

      await tester.scrollUntilVisible(
        find.text('Reset'),
        -300,
        scrollable: pageScroll,
      );
      await tester.ensureVisible(find.text('Reset'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();
      expect(controller.isCustomised, isFalse);
      expect(resumes.active.accentColor, AppColors.navy.toARGB32());
      expect(resumes.active.fontScale, 1.0);
      expect(tester.takeException(), isNull);
    });
  });
}
