import 'package:get/get.dart';
import '../../data/models/resume.dart';
import '../../data/resume_controller.dart';
import '../../data/sample_data.dart';
import '../../theme/app_theme.dart';

/// State for the template gallery + live preview.
class TemplatesController extends GetxController {
  TemplatesController(String initialTemplateId)
    : selectedId = initialTemplateId.obs;

  final RxString selectedId;

  /// Live customisation, initialised from the saved CV in [onInit].
  final accent = AppColors.navy.toARGB32().obs;
  final fontScale = 1.0.obs;

  ResumeController get _resumes => Get.find<ResumeController>();

  @override
  void onInit() {
    super.onInit();
    accent.value = _resumes.active.accentColor;
    fontScale.value = _resumes.active.fontScale;
  }

  /// Preview with the user's own details once they have a name,
  /// otherwise with the clearly dummy sample person. The chosen accent
  /// colour and font size are applied either way, so customising updates
  /// the preview live even before any details are entered.
  bool get usingSample => _resumes.active.fullName.trim().isEmpty;

  ResumeData get previewResume {
    final base = usingSample ? sampleResume() : _resumes.active;
    final copy = ResumeData.fromJson(base.toJson());
    copy.accentColor = accent.value;
    copy.fontScale = fontScale.value;
    return copy;
  }

  bool get isApplied => _resumes.active.templateId == selectedId.value;

  bool get isCustomised =>
      accent.value != AppColors.navy.toARGB32() || fontScale.value != 1.0;

  void select(String id) => selectedId.value = id;

  void setAccent(int value) {
    accent.value = value;
    _resumes.active.accentColor = value;
    _resumes.save();
  }

  void setFontScale(double value) {
    fontScale.value = value;
    _resumes.active.fontScale = value;
    _resumes.save();
  }

  void resetCustomisation() {
    setAccent(AppColors.navy.toARGB32());
    setFontScale(1.0);
  }

  void applySelected() {
    _resumes.active.templateId = selectedId.value;
    _resumes.active.accentColor = accent.value;
    _resumes.active.fontScale = fontScale.value;
    _resumes.save();
  }
}
