import 'package:get/get.dart';
import '../../data/models/resume.dart';
import '../../data/resume_controller.dart';
import '../../data/sample_data.dart';

/// State for the template gallery + live preview.
class TemplatesController extends GetxController {
  TemplatesController(String initialTemplateId)
    : selectedId = initialTemplateId.obs;

  final RxString selectedId;

  ResumeController get _resumes => Get.find<ResumeController>();

  /// Preview with the user's own details once they have a name,
  /// otherwise with the clearly dummy sample person.
  bool get usingSample => _resumes.active.fullName.trim().isEmpty;

  ResumeData get previewResume =>
      usingSample ? sampleResume() : _resumes.active;

  bool get isApplied => _resumes.active.templateId == selectedId.value;

  void select(String id) => selectedId.value = id;

  void applySelected() {
    _resumes.active.templateId = selectedId.value;
    _resumes.save();
  }
}
