import 'package:salam/l10n/language.dart';

/// The families of categories.
enum CategoryGroup {
  road,
  incident,

  /// The app is only for road damage, so it never offers this group.
  emergency,

  /// A group that this version of the app does not know yet.
  unknown,
}

/// The type of a problem, as it is written inside a report.
class CategorySummary {
  const CategorySummary({
    required this.code,
    required this.group,
    required this.names,
  });

  /// Throws a [FormatException] when a field is missing.
  factory CategorySummary.fromJson(Object? json) => switch (json) {
    {
      'code': final String code,
      'group': final String group,
      'name_ar': final String arabic,
      'name_fr': final String french,
      'name_en': final String english,
    } =>
      CategorySummary(
        code: code,
        group: CategoryGroup.values.asNameMap()[group] ?? CategoryGroup.unknown,
        names: {
          AppLanguage.ar: arabic,
          AppLanguage.fr: french,
          AppLanguage.en: english,
        },
      ),
    _ => throw const FormatException('A field of the category is missing.'),
  };

  /// The name of the category for the server, such as `pothole`.
  final String code;
  final CategoryGroup group;
  final Map<AppLanguage, String> names;

  String name(AppLanguage language) => names[language]!;

  Map<String, Object?> toJson() => {
    'code': code,
    'group': group.name,
    for (final MapEntry(key: language, value: name) in names.entries)
      'name_${language.name}': name,
  };
}

/// A category that a report can have.
class Category extends CategorySummary {
  const Category({
    required super.code,
    required super.group,
    required super.names,
    required this.duplicateRadius,
  });

  /// Throws a [FormatException] when a field is missing.
  factory Category.fromJson(Object? json) {
    final summary = CategorySummary.fromJson(json);
    return switch (json) {
      {'duplicate_radius': final int radius} => Category(
        code: summary.code,
        group: summary.group,
        names: summary.names,
        duplicateRadius: radius,
      ),
      _ => throw const FormatException('The radius is missing.'),
    };
  }

  /// In metres. The server joins two reports of this category that are closer.
  final int duplicateRadius;

  @override
  Map<String, Object?> toJson() => {
    ...super.toJson(),
    'duplicate_radius': duplicateRadius,
  };
}
