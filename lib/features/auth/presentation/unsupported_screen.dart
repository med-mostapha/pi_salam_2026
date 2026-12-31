import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/utils/phone.dart';
import 'package:salam/design/widgets/form_page.dart';
import 'package:salam/design/widgets/salam_button.dart';
import 'package:salam/features/auth/application/session_controller.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// For the accounts that are not citizens. A field agent also signs in by SMS.
class UnsupportedScreen extends ConsumerStatefulWidget {
  const UnsupportedScreen({super.key});

  @override
  ConsumerState<UnsupportedScreen> createState() => _UnsupportedScreenState();
}

class _UnsupportedScreenState extends ConsumerState<UnsupportedScreen> {
  var _isLeaving = false;

  Future<void> _signOut() async {
    setState(() => _isLeaving = true);
    await ref.read(sessionProvider.notifier).signOut();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final phone = switch (ref.watch(sessionProvider)) {
      SignedIn(:final user) => displayPhone(user.phone),
      SignedOut() => '',
    };

    return FormPage(
      title: l10n.unsupportedTitle,
      text: l10n.unsupportedText(phone),
      children: [
        SalamButton.primary(
          label: l10n.actionOtherNumber,
          isLoading: _isLeaving,
          onPressed: _signOut,
        ),
      ],
    );
  }
}
