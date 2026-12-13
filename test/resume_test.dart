import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:resume_builder/app/data/models/resume.dart';
import 'package:resume_builder/app/data/resume_controller.dart';
import 'package:resume_builder/app/data/sample_data.dart';
import 'package:resume_builder/app/modules/editor/editor_view.dart';
import 'package:resume_builder/app/modules/home/home_view.dart';
import 'package:resume_builder/app/theme/app_theme.dart';

void main() {
  test('resume json round trip keeps every section', () {
    final original = sampleResume();
    final restored = ResumeData.fromJson(original.toJson());
    expect(restored.fullName, 'Jordan Avery');
    expect(restored.education.single.school, 'Springfield State University');
    expect(restored.experience, hasLength(2));
    expect(restored.skills, contains('Figma'));
    expect(restored.projects, hasLength(2));
    expect(restored.languages.first.level, 'Native');
  });

  test('sample data is clearly dummy', () {
    final sample = sampleResume();
    expect(sample.email, endsWith('@example.com'));
    expect(sample.website, contains('example.com'));
  });

  test('completion grows as sections fill', () {
    final empty = ResumeData();
    expect(empty.completion, 0);
    final full = sampleResume();
    expect(full.completion, 1);
    final partial = ResumeData(fullName: 'A B', skills: ['Dart']);
    expect(partial.completion, greaterThan(0));
    expect(partial.completion, lessThan(1));
  });

  test('duplicate gets a new id and keeps content', () {
    final original = sampleResume();
    final copy = original.copy(title: 'Copy');
    expect(copy.id, isNot(original.id));
    expect(copy.fullName, original.fullName);
    expect(copy.title, 'Copy');
  });

  group('home screen', () {
    setUpAll(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final dir = await Directory.systemTemp.createTemp('resume_builder_test');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (call) async => dir.path,
          );
      await GetStorage.init();
    });

    for (final size in [
      const Size(320, 568),
      const Size(360, 640),
      const Size(390, 844),
      const Size(1280, 800),
    ]) {
      testWidgets('renders without overflow at $size', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        Get.put(ResumeController(), permanent: true);
        addTearDown(() => Get.delete<ResumeController>(force: true));
        await tester.pumpWidget(
          GetMaterialApp(theme: buildAppTheme(), home: const HomeView()),
        );
        await tester.pumpAndSettle();
        expect(find.text('Resume Builder'), findsOneWidget);
        expect(find.textContaining('Build a CV'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('editor personal form renders fields', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Get.put(ResumeController(), permanent: true);
      addTearDown(() => Get.delete<ResumeController>(force: true));
      await tester.pumpWidget(
        GetMaterialApp(
          theme: buildAppTheme(),
          home: const EditorView(section: 'personal'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Personal info'), findsWidgets);
      expect(find.text('Full name'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
