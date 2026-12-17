import 'dart:convert';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'models/resume.dart';

/// Holds every saved CV locally (GetStorage only, nothing leaves the device).
class ResumeController extends GetxController {
  static const _key = 'resumes_v1';
  final _box = GetStorage();

  final resumes = <ResumeData>[].obs;
  final activeId = ''.obs;

  ResumeData get active {
    for (final r in resumes) {
      if (r.id == activeId.value) return r;
    }
    return resumes.first;
  }

  @override
  void onInit() {
    super.onInit();
    final raw = _box.read<String>(_key);
    if (raw != null && raw.isNotEmpty) {
      try {
        final list = jsonDecode(raw) as List;
        resumes.assignAll(
          list.map(
            (e) => ResumeData.fromJson(Map<String, dynamic>.from(e as Map)),
          ),
        );
      } catch (_) {
        resumes.clear();
      }
    }
    if (resumes.isEmpty) resumes.add(ResumeData());
    activeId.value = resumes.first.id;
  }

  void save() {
    active.updatedAt = DateTime.now();
    _box.write(_key, jsonEncode(resumes.map((e) => e.toJson()).toList()));
    resumes.refresh();
  }

  /// Call after editing a field so progress + lists repaint and data persists.
  void touch() => save();

  void createResume() {
    final r = ResumeData(title: 'CV ${resumes.length + 1}');
    resumes.insert(0, r);
    activeId.value = r.id;
    save();
  }

  void select(String id) => activeId.value = id;

  void rename(String id, String title) {
    final clean = title.trim();
    if (clean.isEmpty) return;
    for (final r in resumes) {
      if (r.id == id) r.title = clean;
    }
    save();
  }

  void duplicate(String id) {
    final source = resumes.firstWhere((e) => e.id == id);
    final copy = source.copy(title: '${source.title} copy');
    resumes.insert(0, copy);
    activeId.value = copy.id;
    save();
  }

  void delete(String id) {
    resumes.removeWhere((e) => e.id == id);
    if (resumes.isEmpty) {
      resumes.add(ResumeData());
    }
    if (!resumes.any((e) => e.id == activeId.value)) {
      activeId.value = resumes.first.id;
    }
    save();
  }
}
