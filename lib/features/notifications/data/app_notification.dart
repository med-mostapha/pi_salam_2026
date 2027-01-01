/// Why the server writes to the user.
enum NotificationKind {
  verified('report_verified'),
  rejected('report_rejected'),
  assigned('report_assigned'),
  started('report_started'),
  resolved('report_resolved'),

  /// For the staff, or newer than this version of the app.
  other('');

  const NotificationKind(this.serverName);

  factory NotificationKind.parse(String name) =>
      values.firstWhere((kind) => kind.serverName == name, orElse: () => other);

  final String serverName;
}

/// News about a report.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.message,
    required this.reportId,
    required this.isRead,
    required this.createdAt,
  });

  /// Throws a [FormatException] when a field is missing.
  factory AppNotification.fromJson(Object? json) => switch (json) {
    {
      'id': final String id,
      'kind': final String kind,
      'message': final String message,
      'report': final String reportId,
      'read_at': final String? readAt,
      'created_at': final String createdAt,
    } =>
      AppNotification(
        id: id,
        kind: NotificationKind.parse(kind),
        message: message,
        reportId: reportId,
        isRead: readAt != null,
        createdAt: DateTime.parse(createdAt),
      ),
    _ => throw const FormatException('A field of the news is missing.'),
  };

  final String id;
  final NotificationKind kind;

  /// Written by the server, in the language that the user had at that time.
  final String message;

  /// Not always a report of the user: when theirs was joined to another one, it
  /// is the other one, which they cannot open.
  final String reportId;
  final bool isRead;
  final DateTime createdAt;

  AppNotification asRead() => AppNotification(
    id: id,
    kind: kind,
    message: message,
    reportId: reportId,
    isRead: true,
    createdAt: createdAt,
  );
}
