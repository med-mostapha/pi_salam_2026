/// Where a report is in its life. The server decides it.
enum ReportStatus {
  submitted('submitted'),
  verified('verified'),
  assigned('assigned'),
  inProgress('in_progress'),
  resolved('resolved'),
  closed('closed'),
  rejected('rejected'),

  /// A status that this version of the app does not know yet.
  unknown('');

  const ReportStatus(this.serverName);

  factory ReportStatus.parse(String serverName) => values.firstWhere(
    (status) => status.serverName == serverName,
    orElse: () => unknown,
  );

  final String serverName;
}
