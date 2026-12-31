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
import 'package:salam/features/auth/application/sign_in.dart';
import 'package:salam/l10n/failure_text.dart';
import 'package:salam/l10n/generated/app_localizations.dart';
import 'package:salam/l10n/language.dart';

/// Asks for the code of the SMS. The last digit sends it.
class CodeScreen extends ConsumerStatefulWidget {
  const CodeScreen({super.key});

  @override
  ConsumerState<CodeScreen> createState() => _CodeScreenState();
}

class _CodeScreenState extends ConsumerState<CodeScreen> {
  static const _length = 6;

  /// Kept, because it is forgotten as soon as the session opens.
  late final String _phone = ref.read(signInProvider).phone!;
  final _text = TextEditingController();
  final _focus = FocusNode();
  var _isChecking = false;
  var _isSending = false;
  var _isNewCode = false;
  String Function(AppLocalizations l10n)? _error;
  ApiFailure? _failure;

  /// When the server accepts an attempt again.
  DateTime? _waitEnd;

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged(String code) {
    setState(() {
      _error = null;
      _failure = null;
      _isNewCode = false;
    });
    if (code.length == _length) _check();
  }

  Future<void> _check() async {
    final isWaiting = _waitEnd?.isAfter(clock.now()) ?? false;
    if (_isChecking || _isSending || isWaiting) return;
    final code = _text.text;
    final isComplete = code.length == _length;
    setState(() {
      _isChecking = isComplete;
      _error = isComplete ? null : (l10n) => l10n.errorCodeLength;
      _failure = null;
    });
    if (!isComplete) return;

    ApiFailure? failure;
    try {
      await ref
          .read(signInProvider.notifier)
          .verifyCode(code, AppLanguage.of(context));
    } on ApiFailure catch (error) {
      failure = error;
    }
    if (!mounted) return;
    setState(() {
      _isChecking = false;
      switch (failure) {
        case InvalidRequestFailure() when failure.concerns('code'):
          _error = (l10n) => l10n.errorCode;
          _text.clear();
        case TooManyRequestsFailure():
          _waitEnd = SignInController.waitEnd(failure);
        default:
          _failure = failure;
      }
    });
  }

  Future<void> _sendNewCode() async {
    setState(() {
      _isSending = true;
      _isNewCode = false;
      _failure = null;
    });

    ApiFailure? failure;
    try {
      await ref
          .read(signInProvider.notifier)
          .requestCode(_phone, AppLanguage.of(context));
    } on ApiFailure catch (error) {
      failure = error;
    }
    if (!mounted) return;
    setState(() {
      _isSending = false;
      switch (failure) {
        case null:
          _isNewCode = true;
          _error = null;
          _text.clear();
          _focus.requestFocus();
        case TooManyRequestsFailure():
          // The button counts down again.
          break;
        default:
          _failure = failure;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final failure = _failure;
    final SignIn(:nextCodeAt, :isBlocked) = ref.watch(signInProvider);

    return FormPage(
      title: l10n.codeTitle,
      text: l10n.codeText(displayPhone(_phone)),
      children: [
        SalamTextField(
          label: l10n.fieldCode,
          controller: _text,
          focusNode: _focus,
          isNumber: true,
          keyboardType: TextInputType.number,
          formatters: const [DigitsFormatter(_length)],
          autofillHint: AutofillHints.oneTimeCode,
          autofocus: true,
          readOnly: _isChecking || isBlocked,
          error: isBlocked ? l10n.errorCodeBlocked : _error?.call(l10n),
          onChanged: _onChanged,
          onSubmitted: _check,
        ),
        if (failure != null) Notice.error(l10n.failure(failure)),
        if (_isNewCode) Notice.info(l10n.newCodeSent),
        Countdown(
          until: _waitEnd,
          builder: (context, left) => Column(
            spacing: AppSpacing.space24,
            children: [
              if (left != null)
                Notice.info(
                  l10n.waitBeforeTry(left),
                  spokenMessage: l10n.errorTooManyRequests,
                ),
              SalamButton.primary(
                label: l10n.actionSignIn,
                isLoading: _isChecking,
                onPressed: left == null && !isBlocked && !_isSending
                    ? _check
                    : null,
              ),
            ],
          ),
        ),
        Countdown(
          until: nextCodeAt,
          builder: (context, left) => SalamButton.secondary(
            label: left == null ? l10n.actionNewCode : l10n.newCodeIn(left),
            isLoading: _isSending,
            onPressed: left == null && !_isChecking ? _sendNewCode : null,
          ),
        ),
      ],
    );
  }
}
