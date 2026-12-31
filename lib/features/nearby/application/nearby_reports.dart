import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/reports/category.dart';
import 'package:salam/core/reports/report_status.dart';
import 'package:salam/features/auth/application/session_controller.dart';
import 'package:salam/features/nearby/data/nearby_report.dart';
import 'package:salam/features/nearby/data/nearby_repository.dart';
import 'package:salam/features/reporting/application/report_flow.dart';
import 'package:salam/features/reporting/data/location_service.dart';

/// The pages that show the reports around a place. Each has its own place.
enum NearbyPage { home, map }

/// A circle to search in, with its [radius] in metres.
typedef NearbyArea = ({LatLng center, int radius});

/// The circle that covers a map, from its [center] to its [corner]. A wide map
/// shows more than the server can search: then `isWhole` is false.
({NearbyArea area, bool isWhole}) areaOfMap(LatLng center, LatLng corner) {
  final distance = const Distance().distance(center, corner).ceil();
  return (
    area: (
      center: center,
      radius: distance.clamp(NearbyReports.minRadius, NearbyReports.maxRadius),
    ),
    isWhole: distance <= NearbyReports.maxRadius,
  );
}

/// The reports around a place, and how they were searched.
class NearbyView {
  const NearbyView({
    this.isLocating = false,
    this.problem,
    this.area,
    this.category,
    this.status,
    this.found,
    this.isFull = false,
    this.isSearching = false,
    this.hasMoved = false,
    this.failure,
  });

  final bool isLocating;

  /// Why the position of the phone is unknown.
  final LocationProblem? problem;

  /// The last place that was searched.
  final NearbyArea? area;

  /// Only the reports of this category, by the server.
  final CategorySummary? category;

  /// Only the reports with this status, by the app: the server cannot.
  final ReportStatus? status;

  /// Null until the first answer.
  final List<NearbyReport>? found;

  /// The server had more reports than it gives at once.
  final bool isFull;
  final bool isSearching;

  /// The user moved the map since the last search.
  final bool hasMoved;

  /// Why the last search failed. [found] is then older.
  final ApiFailure? failure;

  /// What the page shows, the nearest first.
  List<NearbyReport> get reports => [
    for (final report in found ?? const <NearbyReport>[])
      if (status == null || report.status == status) report,
  ];

  bool get hasFilter => category != null || status != null;

  NearbyView _with({
    bool? isLocating,
    LocationProblem? Function()? problem,
    NearbyArea? area,
    CategorySummary? Function()? category,
    ReportStatus? Function()? status,
    List<NearbyReport>? found,
    bool? isFull,
    bool? isSearching,
    bool? hasMoved,
    ApiFailure? Function()? failure,
  }) => NearbyView(
    isLocating: isLocating ?? this.isLocating,
    problem: problem == null ? this.problem : problem(),
    area: area ?? this.area,
    category: category == null ? this.category : category(),
    status: status == null ? this.status : status(),
    found: found ?? this.found,
    isFull: isFull ?? this.isFull,
    isSearching: isSearching ?? this.isSearching,
    hasMoved: hasMoved ?? this.hasMoved,
    failure: failure == null ? this.failure : failure(),
  );
}

/// What this user did to a report. Every page that shows it follows.
class NearbyChange {
  const NearbyChange(this.id, {this.confirmations, this.isConfirmedByMe});

  final String id;

  /// Null when the report changed on the server in an unknown way.
  final int? confirmations;
  final bool? isConfirmedByMe;
}

class LastNearbyChange extends Notifier<NearbyChange?> {
  @override
  NearbyChange? build() => null;

  void announce(NearbyChange change) => state = change;
}

final lastNearbyChangeProvider =
    NotifierProvider<LastNearbyChange, NearbyChange?>(LastNearbyChange.new);

/// Searches only when it is told to: never while the user moves the map.
class NearbyReports extends Notifier<NearbyView> {
  /// The least and the most that the server accepts, in metres.
  static const minRadius = 10;
  static const maxRadius = 5000;

  /// The most reports that the server gives at once.
  static const maxReports = 50;

  /// Only the last search and the last position count.
  var _search = 0;
  var _location = 0;

  @override
  NearbyView build() {
    _search++;
    _location++;
    // "Mine" and "confirmed" are different for another person.
    ref
      ..watch(
        sessionProvider.select(
          (session) => session is SignedIn ? session.user.id : null,
        ),
      )
      ..listen(reportFlowProvider.select((flow) => flow.end), (_, end) {
        if (end != null) refresh();
      })
      ..listen(lastNearbyChangeProvider, (_, change) {
        if (change != null) _apply(change);
      });
    return const NearbyView();
  }

  /// Finds the phone. Null when it is unknown, or when the user moved the map
  /// meanwhile.
  Future<LatLng?> locate({required bool mayAsk}) async {
    final location = ++_location;
    state = state._with(isLocating: true, problem: () => null);
    LatLng? place;
    LocationProblem? problem;
    try {
      final position = await ref
          .read(locationServiceProvider)
          .locate(mayAsk: mayAsk);
      place = position.point;
    } on LocationFailure catch (failure) {
      problem = failure.problem;
    }
    if (!ref.mounted || location != _location) return null;
    state = state._with(isLocating: false, problem: () => problem);
    return place;
  }

  /// The user moved the map, and no longer needs a position. The next search
  /// waits for [search].
  void moved() {
    _location++;
    if (state.hasMoved && !state.isLocating && state.problem == null) return;
    state = state._with(hasMoved: true, isLocating: false, problem: () => null);
  }

  Future<void> search(NearbyArea area) {
    state = state._with(area: area, hasMoved: false);
    return refresh();
  }

  /// Searches the same place again.
  Future<void> refresh() async {
    final area = state.area;
    if (area == null) return;
    final search = ++_search;
    state = state._with(isSearching: true);
    try {
      final all = await ref
          .read(nearbyRepositoryProvider)
          .find(
            around: area.center,
            radius: area.radius,
            category: state.category?.code,
          );
      if (!ref.mounted || search != _search) return;
      state = state._with(
        // The app is only for road damage. Others can report emergencies.
        found: [
          for (final report in all)
            if (report.category.group != CategoryGroup.emergency) report,
        ],
        isFull: all.length >= maxReports,
        isSearching: false,
        failure: () => null,
      );
    } on ApiFailure catch (failure) {
      if (!ref.mounted || search != _search) return;
      state = state._with(isSearching: false, failure: () => failure);
    }
  }

  Future<void> filter({CategorySummary? category, ReportStatus? status}) async {
    final isSameCategory = category?.code == state.category?.code;
    state = state._with(category: () => category, status: () => status);
    if (!isSameCategory) await refresh();
  }

  void _apply(NearbyChange change) {
    final NearbyChange(:id, :confirmations, :isConfirmedByMe) = change;
    final found = state.found;
    if (found == null || !found.any((report) => report.id == id)) return;
    if (confirmations == null || isConfirmedByMe == null) {
      refresh();
      return;
    }
    state = state._with(
      found: [
        for (final report in found)
          report.id == id
              ? report.withConfirmations(
                  confirmations,
                  isConfirmedByMe: isConfirmedByMe,
                )
              : report,
      ],
    );
  }
}

final nearbyReportsProvider =
    NotifierProvider.family<NearbyReports, NearbyView, NearbyPage>(
      (_) => NearbyReports(),
    );
