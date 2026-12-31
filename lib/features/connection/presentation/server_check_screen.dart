import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/widgets/state_views.dart';
import 'package:salam/features/connection/application/server_check.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// Shows whether the server answers. For development only.
class ServerCheckScreen extends ConsumerWidget {
  const ServerCheckScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.serverCheckTitle)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: switch (ref.watch(serverCheckProvider)) {
                AsyncValue(isLoading: true) => const LoadingCards(count: 1),
                AsyncError(:final error) => ErrorView(
                  error: error,
                  onRetry: () => ref.invalidate(serverCheckProvider),
                ),
                _ => MessageView(
                  icon: Icons.cloud_done_outlined,
                  message: l10n.serverCheckConnected,
                ),
              },
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.space16),
              child: Text(ref.watch(appConfigProvider).apiBaseUrl),
            ),
          ],
        ),
      ),
    );
  }
}
