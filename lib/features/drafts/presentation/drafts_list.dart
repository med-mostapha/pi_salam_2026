import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/widgets/section_title.dart';
import 'package:salam/design/widgets/state_views.dart';
import 'package:salam/features/drafts/application/drafts.dart';
import 'package:salam/features/drafts/data/saved_draft.dart';
import 'package:salam/features/drafts/presentation/draft_card.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// Every report that is still on the phone.
class DraftsList extends ConsumerWidget {
  const DraftsList({required this.onContinue, super.key});

  final ValueChanged<SavedDraft> onContinue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final drafts = ref.watch(draftsProvider).value;
    if (drafts == null) return const LoadingCards();
    if (drafts.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          child: MessageView(
            icon: Icons.drafts_outlined,
            message: AppLocalizations.of(context).draftsNone,
          ),
        ),
      );
    }

    return ListView.separated(
      key: const PageStorageKey('drafts'),
      padding: const EdgeInsets.all(AppSpacing.space16),
      itemCount: drafts.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.space12),
      itemBuilder: (_, index) => DraftCard(
        drafts[index],
        key: ValueKey(drafts[index].id),
        onContinue: onContinue,
      ),
    );
  }
}

/// The newest ones, for the first page. Takes no place without any.
class UnsentReports extends ConsumerWidget {
  const UnsentReports({required this.onContinue, super.key});

  static const _count = 2;

  final ValueChanged<SavedDraft> onContinue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final drafts = ref.watch(draftsProvider).value ?? const [];
    if (drafts.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.space24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.space12,
        children: [
          SectionTitle(AppLocalizations.of(context).draftsUnsent),
          for (final draft in drafts.take(_count))
            DraftCard(draft, key: ValueKey(draft.id), onContinue: onContinue),
        ],
      ),
    );
  }
}
