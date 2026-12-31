import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/design/widgets/form_page.dart';
import 'package:salam/design/widgets/salam_button.dart';
import 'package:salam/design/widgets/salam_fields.dart';
import 'package:salam/features/auth/application/session_controller.dart';
import 'package:salam/l10n/failure_text.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// Asks for the name, or changes it.
class NameScreen extends ConsumerStatefulWidget {
  const NameScreen({this.onSkip, this.onSaved, super.key});

  /// Goes on without a name. Given for a new user only, who then cannot save an
  /// empty name by mistake.
  final VoidCallback? onSkip;
  final VoidCallback? onSaved;

  @override
  ConsumerState<NameScreen> createState() => _NameScreenState();
}

class _NameScreenState extends ConsumerState<NameScreen> {
  /// The limit of the server.
  static const _maxLength = 120;

  late final _text = TextEditingController(
    text: switch (ref.read(sessionProvider)) {
      SignedIn(:final user) => user.fullName,
      SignedOut() => '',
    },
  );
  var _isSaving = false;
  ApiFailure? _failure;

  bool get _canSave => widget.onSkip == null || _text.text.trim().isNotEmpty;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving || !_canSave) return;
    setState(() {
      _isSaving = true;
      _failure = null;
    });

    ApiFailure? failure;
    try {
      await ref.read(sessionProvider.notifier).saveName(_text.text);
    } on ApiFailure catch (error) {
      failure = error;
    }
    if (!mounted) return;
    setState(() {
      _isSaving = false;
      _failure = failure;
    });
    if (failure == null) widget.onSaved?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final failure = _failure;

    return FormPage(
      title: l10n.nameTitle,
      text: l10n.nameText,
      children: [
        SalamTextField(
          label: l10n.fieldName,
          controller: _text,
          keyboardType: TextInputType.name,
          formatters: [LengthLimitingTextInputFormatter(_maxLength)],
          autofillHint: AutofillHints.name,
          autofocus: true,
          readOnly: _isSaving,
          onChanged: (_) => setState(() => _failure = null),
          onSubmitted: _save,
        ),
        if (failure != null) Notice.error(l10n.failure(failure)),
        SalamButton.primary(
          label: l10n.actionSave,
          isLoading: _isSaving,
          onPressed: _canSave ? _save : null,
        ),
        if (widget.onSkip != null)
          SalamButton.secondary(
            label: l10n.actionSkip,
            onPressed: _isSaving ? null : widget.onSkip,
          ),
      ],
    );
  }
}
