import 'package:get/get.dart';

class EditorController extends GetxController {
  EditorController(this.initialSection);
  final String initialSection;
  late final section = initialSection.obs;
  final skillDraft = ''.obs;

  void select(String value) => section.value = value;
}
