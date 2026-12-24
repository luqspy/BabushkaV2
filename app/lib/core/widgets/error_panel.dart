import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../backend/models.dart';
import '../theme/app_theme.dart';
import 'info_panel.dart';

/// Says what went wrong and what to do next, and is announced by screen
/// readers when it appears (G15).
class ErrorPanel extends StatelessWidget {
  const ErrorPanel(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: InfoPanel(
        icon: Icons.error_outline_rounded,
        tone: BadgeTone.amber,
        body: message,
      ),
    );
  }
}

/// Plain-language text for a [BackendError].
String backendErrorText(
  AppLocalizations l10n,
  BackendError error, {
  bool smsIsDemo = false,
}) => switch (error) {
  BackendError.wrongPassword => l10n.errWrongPassword,
  BackendError.noAccount => l10n.errNoAccount,
  BackendError.alreadyRegistered => l10n.errAlreadyRegistered,
  BackendError.wrongCode => l10n.errWrongCode,
  BackendError.smsNotSent =>
    smsIsDemo ? l10n.errSmsNotSentDemo : l10n.errSmsNotSent,
  BackendError.pairingCodeInvalid => l10n.errPairingInvalid,
  BackendError.tooManyAttempts => l10n.errTooManyAttempts,
  BackendError.weakPassword => l10n.errWeakPassword,
  BackendError.blocked => l10n.errChatBlocked,
  BackendError.tooManyMessages => l10n.errTooManyMessages,
  BackendError.messageInvalid => l10n.errMessageInvalid,
  BackendError.notAllowed => l10n.errChatNotAllowed,
  BackendError.tooManyFriendRequests => l10n.errTooManyFriendRequests,
  BackendError.paused => l10n.errPaused,
  BackendError.contentInvalid => l10n.errContentInvalid,
  BackendError.malayMissing => l10n.errMalayMissing,
  BackendError.notOnSelf => l10n.errNotOnSelf,
  BackendError.lastAdmin => l10n.errLastAdmin,
  BackendError.hasLinks => l10n.errHasLinks,
  BackendError.inUse => l10n.errInUse,
  BackendError.reasonInvalid => l10n.errReasonInvalid,
  BackendError.offline => l10n.errOffline,
  BackendError.unknown => l10n.errUnknown,
};

/// Plain-language text for any error a provider may hold.
String errorText(AppLocalizations l10n, Object? error) =>
    error is BackendException
    ? backendErrorText(l10n, error.error)
    : l10n.errUnknown;
