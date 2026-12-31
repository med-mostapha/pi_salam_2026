import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/reports/report_status.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_radius.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/tokens/app_typography.dart';
import 'package:salam/design/widgets/salam_button.dart';
import 'package:salam/design/widgets/salam_fields.dart';
import 'package:salam/design/widgets/salam_logo.dart';
import 'package:salam/design/widgets/state_views.dart';
import 'package:salam/design/widgets/status_badge.dart';
import 'package:salam/l10n/generated/app_localizations.dart';
import 'package:salam/l10n/language.dart';
import 'package:salam/l10n/language_name.dart';

/// Every component in every state. For development only.
class GalleryScreen extends ConsumerStatefulWidget {
  const GalleryScreen({super.key});

  @override
  ConsumerState<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends ConsumerState<GalleryScreen> {
  static const _textSizes = [100, 130, 200];

  /// In percent. Null follows the text size of the phone.
  int? _textSize;

  Future<void> _chooseLanguage(AppLanguage current) async {
    final l10n = AppLocalizations.of(context);
    final language = await showOptions(
      context,
      title: l10n.languageLabel,
      options: {
        for (final language in AppLanguage.values)
          language: l10n.languageName(language),
      },
      selected: current,
    );
    if (language != null) {
      await ref.read(languageProvider.notifier).choose(language);
    }
  }

  Future<void> _chooseTextSize(int current) async {
    final size = await showOptions(
      context,
      title: AppLocalizations.of(context).galleryTextSize,
      options: {for (final size in _textSizes) size: '$size %'},
      selected: current,
    );
    if (size != null) setState(() => _textSize = size);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = AppLanguage.values.byName(
      Localizations.localeOf(context).languageCode,
    );

    final phone = MediaQuery.of(context);
    final chosenSize = _textSize;
    final textSize = chosenSize ?? (phone.textScaler.scale(1) * 100).round();

    return MediaQuery(
      data: chosenSize == null
          ? phone
          : phone.copyWith(textScaler: TextScaler.linear(chosenSize / 100)),
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.galleryTitle)),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.space16),
            children: [
              SalamSelectField(
                label: l10n.languageLabel,
                value: l10n.languageName(language),
                onTap: () => _chooseLanguage(language),
              ),
              const SizedBox(height: AppSpacing.space16),
              SalamSelectField(
                label: l10n.galleryTextSize,
                value: '$textSize %',
                onTap: () => _chooseTextSize(textSize),
              ),
              _Section(title: l10n.galleryLogo, children: const [_Logos()]),
              _Section(
                title: l10n.galleryText,
                children: const [_TextStyles()],
              ),
              _Section(title: l10n.galleryButtons, children: _buttons(l10n)),
              _Section(title: l10n.galleryFields, children: _fields(l10n)),
              _Section(
                title: l10n.galleryStatuses,
                children: [
                  for (final status in ReportStatus.values) StatusBadge(status),
                ],
              ),
              _Section(title: l10n.galleryStates, children: _states(l10n)),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buttons(AppLocalizations l10n) => [
    SalamButton.primary(label: l10n.actionSendReport, onPressed: () {}),
    SalamButton.primary(
      label: l10n.actionSendReport,
      isLoading: true,
      onPressed: () {},
    ),
    SalamButton.primary(label: l10n.actionContinue, onPressed: null),
    SalamButton.secondary(label: l10n.actionSaveDraft, onPressed: () {}),
    SalamButton.destructive(
      label: l10n.actionDeleteDraft,
      icon: Icons.delete_outline,
      onPressed: () {},
    ),
  ];

  List<Widget> _fields(AppLocalizations l10n) => [
    SalamSelectField(
      label: l10n.fieldCategory,
      hint: l10n.fieldCategoryHint,
      onTap: () {},
    ),
    SalamTextField(
      label: l10n.fieldDescription,
      hint: l10n.fieldDescriptionHint,
      maxLines: 3,
    ),
    SalamTextField(label: l10n.fieldDescription, error: l10n.errorRequired),
  ];

  List<Widget> _states(AppLocalizations l10n) => [
    const LoadingCards(count: 1),
    MessageView(icon: Icons.inbox_outlined, message: l10n.comingSoon),
    ErrorView(error: const NetworkFailure(), onRetry: () {}),
    OfflineBanner(savedAt: DateTime(2026, 12, 31, 14, 5)),
  ];
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.space48),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.space16,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.title),
        ),
        ...children,
      ],
    ),
  );
}

/// The four backgrounds that the design file allows.
class _Logos extends StatelessWidget {
  const _Logos();

  @override
  Widget build(BuildContext context) => GridView.count(
    crossAxisCount: 2,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    mainAxisSpacing: AppSpacing.space8,
    crossAxisSpacing: AppSpacing.space8,
    children: [
      for (final (background, color) in const [
        (AppColors.asphalt, AppColors.lime),
        (AppColors.cream, AppColors.asphalt),
        (AppColors.lime, AppColors.asphalt),
        (AppColors.white, AppColors.asphalt),
      ])
        DecoratedBox(
          decoration: BoxDecoration(
            color: background,
            borderRadius: AppRadius.card,
          ),
          child: Center(
            child: SalamLogo(height: AppSpacing.space48 * 2, color: color),
          ),
        ),
    ],
  );
}

class _TextStyles extends StatelessWidget {
  const _TextStyles();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.space12,
      children: [
        for (final style in [
          text.display,
          text.heading,
          text.title,
          text.label,
          text.body,
          text.caption,
        ])
          Text(AppLocalizations.of(context).tagline, style: style),
      ],
    );
  }
}
