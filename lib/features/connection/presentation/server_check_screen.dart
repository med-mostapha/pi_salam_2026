import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/features/connection/application/server_check.dart';
import 'package:salam/l10n/failure_text.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// Shows whether the server answers. For development only.
class ServerCheckScreen extends ConsumerWidget {
  const ServerCheckScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final check = ref.watch(serverCheckProvider);

    final (icon, text) = switch (check) {
      AsyncValue(isLoading: true) => (
        const CircularProgressIndicator(),
        l10n.serverCheckLoading,
      ),
      AsyncError(:final error) => (
        const Icon(Icons.cloud_off_outlined),
        l10n.failure(error),
      ),
      _ => (const Icon(Icons.cloud_done_outlined), l10n.serverCheckConnected),
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.serverCheckTitle)),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Screen readers announce each new state.
              Semantics(
                liveRegion: true,
                child: ListTile(
                  leading: icon,
                  title: Text(text),
                  subtitle: Text(ref.watch(appConfigProvider).apiBaseUrl),
                ),
              ),
              if (check.hasError && !check.isLoading)
                FilledButton(
                  onPressed: () => ref.invalidate(serverCheckProvider),
                  child: Text(l10n.actionRetry),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
