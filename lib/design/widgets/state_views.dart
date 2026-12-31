import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/utils/dates.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_radius.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/tokens/app_typography.dart';
import 'package:salam/design/widgets/salam_button.dart';
import 'package:salam/l10n/failure_text.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// Holds the place of a list of cards while it loads.
class LoadingCards extends StatefulWidget {
  const LoadingCards({this.count = 3, super.key});

  final int count;

  @override
  State<LoadingCards> createState() => _LoadingCardsState();
}

class _LoadingCardsState extends State<LoadingCards>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
    lowerBound: 0.5,
    value: 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse.value = 1;
    } else if (!_pulse.isAnimating) {
      unawaited(_pulse.repeat(reverse: true));
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context).stateLoading,
    liveRegion: true,
    child: FadeTransition(
      opacity: _pulse,
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.space16),
        itemCount: widget.count,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.space12),
        itemBuilder: (_, _) => const _PlaceholderCard(),
      ),
    ),
  );
}

class _PlaceholderCard extends StatelessWidget {
  const _PlaceholderCard();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.cream,
      borderRadius: AppRadius.card,
    ),
    child: Padding(
      padding: EdgeInsets.all(AppSpacing.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.space12,
        children: [
          _PlaceholderLine(part: 0.6),
          _PlaceholderLine(part: 1),
          _PlaceholderLine(part: 0.3),
        ],
      ),
    ),
  );
}

class _PlaceholderLine extends StatelessWidget {
  const _PlaceholderLine({required this.part});

  /// How much of the width it takes, from 0 to 1.
  final double part;

  @override
  Widget build(BuildContext context) => FractionallySizedBox(
    widthFactor: part,
    child: const SizedBox(
      height: AppSpacing.space16,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.divider,
          borderRadius: AppRadius.field,
        ),
      ),
    ),
  );
}

/// One sentence with an icon and, when it helps, one action.
///
/// For a page without content, or for the result of an action.
class MessageView extends StatelessWidget {
  const MessageView({
    required this.icon,
    required this.message,
    this.action,
    super.key,
  });

  final IconData icon;
  final String message;
  final SalamButton? action;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.space24),
      child: Column(
        spacing: AppSpacing.space24,
        children: [
          Icon(icon, size: AppSpacing.space48, color: AppColors.gray),
          Semantics(
            liveRegion: true,
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.body,
            ),
          ),
          ?action,
        ],
      ),
    ),
  );
}

/// Says what went wrong and offers to try again.
class ErrorView extends StatelessWidget {
  const ErrorView({required this.error, required this.onRetry, super.key});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return MessageView(
      icon: switch (error) {
        NetworkFailure() => Icons.cloud_off_outlined,
        TimeoutFailure() => Icons.hourglass_empty_outlined,
        _ => Icons.error_outline,
      },
      message: l10n.failure(error),
      action: SalamButton.primary(
        label: l10n.actionRetry,
        icon: Icons.refresh,
        onPressed: onRetry,
      ),
    );
  }
}

/// Goes above content that was saved on the phone and may be out of date.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({required this.savedAt, super.key});

  final DateTime savedAt;

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    final date = formatDateTime(savedAt, language);

    return Semantics(
      liveRegion: true,
      child: ColoredBox(
        color: AppColors.pending,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.space16,
            vertical: AppSpacing.space12,
          ),
          child: Row(
            spacing: AppSpacing.space12,
            children: [
              const Icon(Icons.wifi_off, color: AppColors.asphalt),
              Expanded(
                child: Text(AppLocalizations.of(context).stateOffline(date)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
