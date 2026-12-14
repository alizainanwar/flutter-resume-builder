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

    test('catalog has the three Day 2 templates', () {
      expect(
        templateCatalog.map((t) => t.id),
        containsAll(['ats', 'europass', 'modern']),
      );
      expect(templateById('unknown').id, 'modern');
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
        expect(find.text('ATS Classic'), findsOneWidget);
        expect(find.text('Europass'), findsOneWidget);
        expect(find.text('Modern'), findsOneWidget);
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
  });
}
