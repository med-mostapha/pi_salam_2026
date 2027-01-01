import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/utils/phone.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/widgets/confirm_sheet.dart';
import 'package:salam/design/widgets/language_choice.dart';
import 'package:salam/design/widgets/salam_button.dart';
import 'package:salam/features/auth/application/session_controller.dart';
import 'package:salam/features/drafts/application/drafts.dart';
import 'package:salam/l10n/generated/app_localizations.dart';
import 'package:salam/l10n/language.dart';
import 'package:salam/l10n/language_name.dart';

/// The name, the phone number, the language and the way out.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({
    required this.onEditName,
    this.links = const [],
    super.key,
  });

  final VoidCallback onEditName;

  /// Goes below the profile.
  final List<Widget> links;

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  var _isLeaving = false;

  Future<void> _signOut() async {
    final l10n = AppLocalizations.of(context);
    final unsent = ref.read(draftsProvider).value?.length ?? 0;
    final isConfirmed = await confirm(
      context,
      title: l10n.signOutTitle,
      text: unsent == 0
          ? l10n.signOutText
          : '${l10n.signOutDrafts(unsent)} ${l10n.signOutText}',
      action: l10n.actionSignOut,
      icon: Icons.logout,
    );
    if (!isConfirmed || !mounted) return;
    setState(() => _isLeaving = true);
    await ref.read(sessionProvider.notifier).signOut();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (name, phone) = switch (ref.watch(sessionProvider)) {
      SignedIn(:final user) => (user.fullName, displayPhone(user.phone)),
      // For a moment, while the page closes after a sign-out.
      SignedOut() => ('', ''),
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabProfile)),
      body: SafeArea(
        child: ListView(
          children: [
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(l10n.fieldName),
              subtitle: Text(name.isEmpty ? l10n.profileNoName : name),
              trailing: const Icon(Icons.edit_outlined),
              onTap: widget.onEditName,
            ),
            ListTile(
              leading: const Icon(Icons.phone_outlined),
              title: Text(l10n.fieldPhone),
              subtitle: Text(phone),
            ),
            ListTile(
              leading: const Icon(Icons.language),
              title: Text(l10n.languageLabel),
              subtitle: Text(l10n.languageName(AppLanguage.of(context))),
              trailing: const Icon(Icons.expand_more),
              onTap: () => chooseLanguage(context, ref),
            ),
            ...widget.links,
            Padding(
              padding: const EdgeInsets.all(AppSpacing.space16),
              child: SalamButton.destructive(
                label: l10n.actionSignOut,
                icon: Icons.logout,
                isLoading: _isLeaving,
                onPressed: _signOut,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
