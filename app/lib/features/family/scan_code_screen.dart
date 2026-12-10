import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/error_panel.dart';
import '../../l10n/gen/app_localizations.dart';
import 'pairing.dart';

/// Caregiver (phone only): point the camera at the senior's QR code. Returns
/// the 6-digit code to the link screen, which still asks before linking.
class ScanCodeScreen extends StatefulWidget {
  const ScanCodeScreen({super.key});

  @override
  State<ScanCodeScreen> createState() => _ScanCodeScreenState();
}

class _ScanCodeScreenState extends State<ScanCodeScreen> {
  var _done = false;

  void _detect(BarcodeCapture capture) {
    if (_done) return;
    for (final barcode in capture.barcodes) {
      final code = codeFromQr(barcode.rawValue);
      if (code != null) {
        _done = true;
        context.pop(code);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      title: l10n.scanQr,
      showSettings: false,
      children: [
        Text(l10n.scanQrHelp, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: AppTokens.gap),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppTokens.radius),
          child: SizedBox(
            height: 320,
            child: MobileScanner(
              onDetect: _detect,
              errorBuilder: (context, error) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.gap),
                  child: ErrorPanel(l10n.cameraUnavailable),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
