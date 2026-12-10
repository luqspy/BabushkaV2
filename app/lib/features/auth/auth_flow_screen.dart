import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/backend/backend.dart';
import '../../core/backend/models.dart';
import '../../core/models/user_role.dart';
import '../../core/phone.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/busy_button.dart';
import '../../core/widgets/code_input.dart';
import '../../core/widgets/error_panel.dart';
import '../../core/widgets/info_panel.dart';
import '../../core/widgets/tappable_card.dart';
import '../../l10n/gen/app_localizations.dart';

enum AuthMode { signUp, signIn }

enum _Step { role, name, contact, secret }

/// Sign-up and sign-in, one question per screen with "Step 2 of 4" (skill §6).
///
/// Sign-up: who the account is for → name → mobile number (or email) →
/// SMS code (or password). Sign-in skips the first two. When the account is
/// ready the router moves on by itself: to the privacy notice, then home.
class AuthFlowScreen extends ConsumerStatefulWidget {
  const AuthFlowScreen({super.key, required this.mode});

  final AuthMode mode;

  @override
  ConsumerState<AuthFlowScreen> createState() => _AuthFlowScreenState();
}

class _AuthFlowScreenState extends ConsumerState<AuthFlowScreen> {
  late final List<_Step> _steps = widget.mode == AuthMode.signUp
      ? _Step.values
      : const [_Step.contact, _Step.secret];
  var _index = 0;

  UserRole _role = UserRole.senior;
  var _usePhone = true;
  var _showPassword = false;
  var _busy = false;
  String? _phone;
  String? _fieldError;
  BackendError? _error;
  String? _notice;

  final _name = TextEditingController();
  final _phoneText = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _code = TextEditingController();

  _Step get _step => _steps[_index];
  Backend get _backend => ref.read(backendProvider)!;

  @override
  void dispose() {
    for (final c in [_name, _phoneText, _email, _password, _code]) {
      c.dispose();
    }
    super.dispose();
  }

  void _goTo(int index) => setState(() {
    _index = index;
    _fieldError = null;
    _error = null;
    _notice = null;
  });

  SignUpDetails? get _details => widget.mode == AuthMode.signUp
      ? SignUpDetails(
          role: _role,
          fullName: _name.text.trim(),
          locale: Localizations.localeOf(context).languageCode,
        )
      : null;

  /// Runs a backend call with the busy state and error panel handled.
  Future<bool> _run(Future<void> Function() call) async {
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      await call();
      return true;
    } on BackendException catch (e) {
      if (mounted) setState(() => _error = e.error);
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _submitName() {
    final l10n = AppLocalizations.of(context);
    if (_name.text.trim().isEmpty) {
      setState(() => _fieldError = l10n.nameRequired);
      return;
    }
    _goTo(_index + 1);
  }

  Future<void> _submitContact() async {
    final l10n = AppLocalizations.of(context);
    if (_usePhone) {
      final phone = normaliseMalaysianMobile(_phoneText.text);
      if (phone == null) {
        setState(() => _fieldError = l10n.phoneInvalid);
        return;
      }
      _phone = phone;
      final sent = await _run(
        () => _backend.sendPhoneCode(phone, signUp: _details),
      );
      if (sent && mounted) {
        _code.clear();
        _goTo(_index + 1);
      }
    } else {
      final email = _email.text.trim();
      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
        setState(() => _fieldError = l10n.emailInvalid);
        return;
      }
      _goTo(_index + 1);
    }
  }

  Future<void> _submitSecret() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    if (_usePhone) {
      if (_code.text.length != CodeInput.length) return;
      await _run(() => _backend.verifyPhoneCode(_phone!, _code.text));
      return;
    }
    final password = _password.text;
    if (widget.mode == AuthMode.signUp && password.length < 8) {
      setState(() => _fieldError = l10n.passwordTooShort);
      return;
    }
    final email = _email.text.trim();
    await _run(
      () => widget.mode == AuthMode.signUp
          ? _backend.signUpWithEmail(email, password, _details!)
          : _backend.signInWithEmail(email, password),
    );
  }

  Future<void> _resend() async {
    final l10n = AppLocalizations.of(context);
    final ok = await _run(
      () => _backend.sendPhoneCode(_phone!, signUp: _details),
    );
    if (ok && mounted) setState(() => _notice = l10n.codeResent);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (title, children) = switch (_step) {
      _Step.role => (l10n.whoIsAccountFor, _roleStep(l10n)),
      _Step.name => (l10n.askName, _nameStep(l10n)),
      _Step.contact => (
        _usePhone ? l10n.askPhone : l10n.askEmail,
        _contactStep(l10n),
      ),
      _Step.secret => (
        _usePhone
            ? l10n.askCode
            : widget.mode == AuthMode.signUp
            ? l10n.askNewPassword
            : l10n.askPassword,
        _secretStep(l10n),
      ),
    };

    return AppPage(
      lead: l10n.stepOf(_index + 1, _steps.length),
      title: title,
      semanticTitle: '${l10n.stepOf(_index + 1, _steps.length)}. $title',
      onBack: _index > 0 ? () => _goTo(_index - 1) : null,
      children: [
        ...children,
        if (_error != null) ...[
          const SizedBox(height: AppTokens.gap),
          ErrorPanel(
            backendErrorText(l10n, _error!, smsIsDemo: _backend.smsIsDemo),
          ),
        ],
        if (_notice != null) ...[
          const SizedBox(height: AppTokens.gap),
          Semantics(
            liveRegion: true,
            child: InfoPanel(
              icon: Icons.sms_rounded,
              tone: BadgeTone.teal,
              body: _notice!,
            ),
          ),
        ],
      ],
    );
  }

  List<Widget> _roleStep(AppLocalizations l10n) => [
    ActionCard(
      icon: Icons.elderly_rounded,
      title: l10n.accountForMe,
      description: l10n.accountForMeHint,
      onTap: () {
        _role = UserRole.senior;
        _goTo(_index + 1);
      },
    ),
    const SizedBox(height: AppTokens.gap),
    ActionCard(
      icon: Icons.family_restroom_rounded,
      title: l10n.accountForCaregiver,
      description: l10n.accountForCaregiverHint,
      onTap: () {
        _role = UserRole.caregiver;
        _goTo(_index + 1);
      },
    ),
  ];

  List<Widget> _nameStep(AppLocalizations l10n) => [
    TextField(
      controller: _name,
      autofocus: true,
      textCapitalization: TextCapitalization.words,
      autofillHints: const [AutofillHints.name],
      textInputAction: TextInputAction.next,
      maxLength: 120,
      onSubmitted: (_) => _submitName(),
      decoration: InputDecoration(
        labelText: l10n.nameLabel,
        hintText: l10n.nameHint,
        errorText: _fieldError,
        counterText: '',
      ),
    ),
    const SizedBox(height: AppTokens.gap * 1.5),
    FilledButton(onPressed: _submitName, child: Text(l10n.next)),
  ];

  List<Widget> _contactStep(AppLocalizations l10n) => [
    if (_usePhone)
      TextField(
        controller: _phoneText,
        autofocus: true,
        keyboardType: TextInputType.phone,
        autofillHints: const [AutofillHints.telephoneNumber],
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-\s]')),
        ],
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submitContact(),
        decoration: InputDecoration(
          labelText: l10n.phoneLabel,
          hintText: l10n.phoneHint,
          errorText: _fieldError,
        ),
      )
    else
      TextField(
        controller: _email,
        autofocus: true,
        keyboardType: TextInputType.emailAddress,
        autofillHints: const [AutofillHints.email],
        autocorrect: false,
        textInputAction: TextInputAction.next,
        onSubmitted: (_) => _submitContact(),
        decoration: InputDecoration(
          labelText: l10n.emailLabel,
          errorText: _fieldError,
        ),
      ),
    const SizedBox(height: AppTokens.gap * 1.5),
    BusyButton(
      label: _usePhone ? l10n.sendCode : l10n.next,
      busyLabel: l10n.sending,
      busy: _busy,
      onPressed: _submitContact,
    ),
    const SizedBox(height: 8),
    Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton(
        onPressed: () => setState(() {
          _usePhone = !_usePhone;
          _fieldError = null;
          _error = null;
        }),
        child: Text(_usePhone ? l10n.useEmailInstead : l10n.usePhoneInstead),
      ),
    ),
    if (_usePhone && _backend.smsIsDemo) ...[
      const SizedBox(height: AppTokens.gap),
      InfoPanel(
        icon: Icons.science_rounded,
        tone: BadgeTone.amber,
        title: l10n.smsDemoTitle,
        body: l10n.smsDemoBody,
      ),
    ],
  ];

  List<Widget> _secretStep(AppLocalizations l10n) {
    final text = Theme.of(context).textTheme;
    if (_usePhone) {
      return [
        Text(
          l10n.codeSentTo(formatMalaysianMobile(_phone!)),
          style: text.bodyLarge,
        ),
        const SizedBox(height: AppTokens.gap),
        CodeInput(
          controller: _code,
          label: l10n.codeLabel,
          onCompleted: (_) => _submitSecret(),
        ),
        const SizedBox(height: AppTokens.gap),
        InfoPanel(
          icon: Icons.shield_rounded,
          tone: BadgeTone.amber,
          body: l10n.codeNeverShare,
        ),
        const SizedBox(height: AppTokens.gap * 1.5),
        BusyButton(
          label: l10n.confirm,
          busyLabel: l10n.checking,
          busy: _busy,
          onPressed: _submitSecret,
        ),
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: _busy ? null : _resend,
            child: Text(l10n.resendCode),
          ),
        ),
      ];
    }
    return [
      TextField(
        controller: _password,
        autofocus: true,
        obscureText: !_showPassword,
        autofillHints: [
          widget.mode == AuthMode.signUp
              ? AutofillHints.newPassword
              : AutofillHints.password,
        ],
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submitSecret(),
        decoration: InputDecoration(
          labelText: l10n.passwordLabel,
          helperText: widget.mode == AuthMode.signUp ? l10n.passwordRule : null,
          errorText: _fieldError,
        ),
      ),
      const SizedBox(height: 8),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
          onPressed: () => setState(() => _showPassword = !_showPassword),
          icon: Icon(
            _showPassword
                ? Icons.visibility_off_rounded
                : Icons.visibility_rounded,
          ),
          label: Text(_showPassword ? l10n.hidePassword : l10n.showPassword),
        ),
      ),
      const SizedBox(height: AppTokens.gap),
      BusyButton(
        label: widget.mode == AuthMode.signUp
            ? l10n.createAccount
            : l10n.signIn,
        busyLabel: l10n.checking,
        busy: _busy,
        onPressed: _submitSecret,
      ),
    ];
  }
}
