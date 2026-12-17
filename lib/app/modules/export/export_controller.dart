import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:printing/printing.dart';

import '../../data/models/resume.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'pdf_builder.dart';

/// PDF export: build the file, then share it or open the system
/// print/save dialog. Works on Android, iOS and web.
class ExportController extends GetxController {
  final isExporting = false.obs;

  Future<void> sharePdf(ResumeData resume, {String? templateId}) async {
    if (isExporting.value) return;
    isExporting.value = true;
    try {
      final bytes = await buildResumePdf(resume, templateId: templateId);
      await Printing.sharePdf(bytes: bytes, filename: pdfFileName(resume));
    } catch (_) {
      _failed();
    } finally {
      isExporting.value = false;
    }
  }

  Future<void> printOrSavePdf(ResumeData resume, {String? templateId}) async {
    if (isExporting.value) return;
    isExporting.value = true;
    try {
      await Printing.layoutPdf(
        name: pdfFileName(resume),
        onLayout: (_) => buildResumePdf(resume, templateId: templateId),
      );
    } catch (_) {
      _failed();
    } finally {
      isExporting.value = false;
    }
  }

  void _failed() {
    Get.snackbar(
      'Export failed',
      'Something went wrong building the PDF. Please try again.',
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
    );
  }
}

ExportController exportController() => Get.isRegistered<ExportController>()
    ? Get.find<ExportController>()
    : Get.put(ExportController(), permanent: true);

/// Bottom sheet with the two export routes: share, or print/save.
void showExportSheet(ResumeData resume, {String? templateId}) {
  final c = exportController();
  Get.bottomSheet(
    Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.line,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('Export as PDF', style: Get.textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(
              '${pdfFileName(resume)}  ·  A4, ready to send',
              style: Get.textTheme.bodySmall,
            ),
            const SizedBox(height: 20),
            _ExportOption(
              icon: Icons.share_rounded,
              color: AppColors.navy,
              background: AppColors.goldSoft,
              title: 'Share PDF',
              subtitle: 'Send it by email, WhatsApp or any app',
              onTap: () {
                Get.back();
                c.sharePdf(resume, templateId: templateId);
              },
            ),
            const SizedBox(height: 12),
            _ExportOption(
              icon: Icons.print_rounded,
              color: AppColors.teal,
              background: AppColors.tealSoft,
              title: 'Print or save',
              subtitle: 'Open the print dialog and save as a file',
              onTap: () {
                Get.back();
                c.printOrSavePdf(resume, templateId: templateId);
              },
            ),
          ],
        ),
      ),
    ),
  );
}

class _ExportOption extends StatelessWidget {
  const _ExportOption({
    required this.icon,
    required this.color,
    required this.background,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color, background;
  final String title, subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Row(
        children: [
          IconTile(icon: icon, color: color, background: background),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
        ],
      ),
    );
  }
}
