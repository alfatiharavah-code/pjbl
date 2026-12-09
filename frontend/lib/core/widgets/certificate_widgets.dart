import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/user_model.dart';
import '../config/api_config.dart';
import '../constants/app_colors.dart';

/// Small pill showing a certificate's admin review status.
class CertificateStatusBadge extends StatelessWidget {
  const CertificateStatusBadge({super.key, required this.certificate});

  final CertificateItem certificate;

  @override
  Widget build(BuildContext context) {
    final (Color fg, Color bg, IconData icon) = switch (certificate.status) {
      CertificateItem.statusVerified => (
        AppColors.success,
        AppColors.successLight,
        Icons.verified_rounded,
      ),
      CertificateItem.statusRejected => (
        AppColors.danger,
        AppColors.dangerLight,
        Icons.cancel_outlined,
      ),
      _ => (AppColors.warning, AppColors.warningLight, Icons.schedule_rounded),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: fg),
          const SizedBox(width: 4),
          Text(
            certificate.statusLabel,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

/// Opens a certificate's uploaded file (image or PDF) in the browser / viewer.
Future<void> openCertificateFile(
  BuildContext context,
  CertificateItem certificate,
) async {
  final url = ApiConfig.resolveUrl(certificate.fileUrl);
  final uri = url == null ? null : Uri.tryParse(url);

  final opened =
      uri != null && await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!opened && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('File sertifikat tidak dapat dibuka.')),
    );
  }
}
