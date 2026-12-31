import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/utils/digits.dart';
import 'package:salam/core/utils/phone.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/widgets/countdown.dart';
import 'package:salam/design/widgets/form_page.dart';
import 'package:salam/design/widgets/salam_button.dart';
import 'package:salam/design/widgets/salam_fields.dart';
import 'package:salam/features/auth/application/session_controller.dart';
import 'package:salam/features/auth/application/sign_in.dart';
import 'package:salam/l10n/failure_text.dart';
import 'package:salam/l10n/generated/app_localizations.dart';
import 'package:salam/l10n/language.dart';

/// Asks for the phone number, then for a code by SMS.
class PhoneScreen extends ConsumerStatefulWidget {
  const PhoneScreen({required this.onCodeSent, super.key});

  final VoidCallback onCodeSent;

  @override
  ConsumerState<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends ConsumerState<PhoneScreen> {
  final _text = TextEditingController();
  var _isSending = false;
  var _isRefused = false;
  ApiFailure? _failure;

  /// When the server accepts a request again.
  DateTime? _waitEnd;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_isSending || (_waitEnd?.isAfter(clock.now()) ?? false)) return;
    final phone = toServerPhone(_text.text);
    setState(() {
      _isRefused = phone == null;
      _isSending = phone != null;
      _failure = null;
    });
    if (phone == null) return;

    ApiFailure? failure;
    try {
      await ref
          .read(signInProvider.notifier)
          .requestCode(phone, AppLanguage.of(context));
    } on ApiFailure catch (error) {
      failure = error;
    }
    if (!mounted) return;
    setState(() {
      _isSending = false;
      switch (failure) {
        case InvalidRequestFailure() when failure.concerns('phone'):
          _isRefused = true;
        case TooManyRequestsFailure():
          _waitEnd = SignInController.waitEnd(failure);
        default:
          _failure = failure;
      }
    });
    if (failure == null) widget.onCodeSent();
  }

  /// Another number may have no wait.
  void _onChanged(String _) => setState(() {
    _isRefused = false;
    _failure = null;
    _waitEnd = null;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final failure = _failure;
    final session = ref.watch(sessionProvider);

    return FormPage(
      title: l10n.phoneTitle,
      text: l10n.phoneText,
      children: [
        if (session case SignedOut(hasExpired: true))
          Notice.info(l10n.sessionExpired),
        SalamTextField(
          label: l10n.fieldPhone,
          controller: _text,
          prefix: countryCode,
          isNumber: true,
          keyboardType: TextInputType.phone,
          formatters: const [
            DigitsFormatter(phoneLength, clean: nationalNumber),
          ],
          autofillHint: AutofillHints.telephoneNumber,
          autofocus: true,
          readOnly: _isSending,
          error: _isRefused ? l10n.errorPhone : null,
          onChanged: _onChanged,
          onSubmitted: _send,
        ),
        if (failure != null) Notice.error(l10n.failure(failure)),
        Countdown(
          until: _waitEnd,
          builder: (context, left) => Column(
            spacing: AppSpacing.space24,
            children: [
              if (left != null)
                Notice.info(
                  l10n.waitBeforeCode(left),
                  spokenMessage: l10n.errorTooManyRequests,
                ),
              SalamButton.primary(
                label: l10n.actionSendCode,
                isLoading: _isSending,
                onPressed: left == null ? _send : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
