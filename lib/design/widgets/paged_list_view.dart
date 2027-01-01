import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/paging/paged.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_radius.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/widgets/form_page.dart';
import 'package:salam/design/widgets/salam_button.dart';
import 'package:salam/design/widgets/state_views.dart';
import 'package:salam/l10n/failure_text.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// A list of the server with all its states. It reads the next page near its
/// end, and the first one again when it is pulled down.
class PagedListView<T> extends StatelessWidget {
  const PagedListView(
    this.answer, {
    required this.name,
    required this.onRefresh,
    required this.onMore,
    required this.oldText,
    required this.empty,
    required this.itemBuilder,
    super.key,
  });

  final AsyncValue<Paged<T>> answer;

  /// Keeps the place in the list while another tab is open.
  final String name;
  final Future<Object?> Function() onRefresh;
  final Future<void> Function() onMore;

  /// Says that the list can be out of date, after the reason.
  final String oldText;
  final Widget empty;
  final Widget Function(T item) itemBuilder;

  Future<void> _refresh() async {
    try {
      await onRefresh();
    } on ApiFailure {
      // The page shows it.
    }
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    color: AppColors.asphalt,
    onRefresh: _refresh,
    child: switch (answer) {
      AsyncValue(value: final list?, hasError: false) when list.items.isEmpty =>
        _FullPage(top: _banner(list), child: empty),
      AsyncValue(value: final list?) when list.items.isNotEmpty => _list(
        context,
        list,
        // A new attempt is on its way: its circle is enough.
        answer.isLoading ? null : answer.error,
      ),
      AsyncError(:final error) when !answer.isLoading => _FullPage(
        child: ErrorView(error: error, onRetry: _refresh),
      ),
      _ => const LoadingCards(),
    },
  );

  Widget? _banner(Paged<T> list) => switch (list.savedAt) {
    null => null,
    final date => OfflineBanner(savedAt: date),
  };

  /// [failure] is why the items could not be read again.
  Widget _list(BuildContext context, Paged<T> list, Object? failure) {
    final l10n = AppLocalizations.of(context);
    final items = list.items;
    // They scroll away: large text needs the whole page for the items.
    final notices = [
      if (failure != null) Notice.error('${l10n.failure(failure)} $oldText'),
      if (_banner(list) case final banner?)
        ClipRRect(borderRadius: AppRadius.card, child: banner),
    ];

    return ListView.separated(
      key: PageStorageKey(name),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.space16),
      itemCount: notices.length + items.length + (list.hasMore ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.space12),
      itemBuilder: (_, index) {
        if (index < notices.length) return notices[index];
        final place = index - notices.length;
        if (place < items.length) return itemBuilder(items[place]);
        return switch (list.moreFailure) {
          null => _More(key: ValueKey(list.nextPage), onVisible: onMore),
          final failure => _MoreFailed(failure, onRetry: onMore),
        };
      },
    );
  }
}

/// The end of the list, when the server has more. It asks for them as soon as
/// it comes near the screen.
class _More extends StatefulWidget {
  const _More({required this.onVisible, super.key});

  final VoidCallback onVisible;

  @override
  State<_More> createState() => _MoreState();
}

class _MoreState extends State<_More> {
  @override
  void initState() {
    super.initState();
    // Not while the list is being built.
    Future.microtask(widget.onVisible);
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.space16),
    child: Center(
      child: CircularProgressIndicator(
        semanticsLabel: AppLocalizations.of(context).stateLoading,
      ),
    ),
  );
}

class _MoreFailed extends StatefulWidget {
  const _MoreFailed(this.failure, {required this.onRetry});

  final Object failure;
  final Future<void> Function() onRetry;

  @override
  State<_MoreFailed> createState() => _MoreFailedState();
}

class _MoreFailedState extends State<_MoreFailed> {
  var _isBusy = false;

  Future<void> _retry() async {
    setState(() => _isBusy = true);
    await widget.onRetry();
    if (mounted) setState(() => _isBusy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      spacing: AppSpacing.space12,
      children: [
        Notice.error(l10n.failure(widget.failure)),
        SalamButton.secondary(
          label: l10n.actionRetry,
          icon: Icons.refresh,
          isLoading: _isBusy,
          onPressed: _retry,
        ),
      ],
    );
  }
}

/// Fills the page, and can still be pulled down.
class _FullPage extends StatelessWidget {
  const _FullPage({required this.child, this.top});

  final Widget child;
  final Widget? top;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, page) => SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ?top,
          SizedBox(height: page.maxHeight, child: child),
        ],
      ),
    ),
  );
}
