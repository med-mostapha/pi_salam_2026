/// Every server path the citizen app uses.
///
/// Django needs the final slash. The codes E1 to E18 are those of the plan,
/// section 2.3.
abstract final class ApiPaths {
  /// These work without a session. The others need an access token.
  static const public = {health, requestCode, verifyCode, refreshSession};

  /// E1. Outside `/api/v1`.
  static const health = '/health/';

  /// E2.
  static const requestCode = '/api/v1/auth/code/request/';

  /// E3.
  static const verifyCode = '/api/v1/auth/code/verify/';

  /// E4.
  static const refreshSession = '/api/v1/auth/refresh/';

  /// E5.
  static const signOut = '/api/v1/auth/logout/';

  /// E6 and E7.
  static const me = '/api/v1/me/';

  /// E8.
  static const categories = '/api/v1/categories/';

  /// E9.
  static const nearbyReports = '/api/v1/reports/nearby/';

  /// E10 and E11.
  static String confirmReport(String id) => '/api/v1/reports/$id/confirm/';

  /// E12 and E13.
  static const reports = '/api/v1/reports/';

  /// E14.
  static String report(String id) => '/api/v1/reports/$id/';

  /// E15.
  static const notifications = '/api/v1/notifications/';

  /// E16.
  static String readNotification(String id) =>
      '/api/v1/notifications/$id/read/';

  /// E17.
  static const readAllNotifications = '/api/v1/notifications/read-all/';

  /// E18.
  static const unreadNotificationCount = '/api/v1/notifications/unread-count/';
}
