import 'dart:async';
import 'dart:ui' as ui;

import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/painting.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:latlong2/latlong.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/network/network_status.dart';
import 'package:salam/core/reports/category.dart';
import 'package:salam/design/widgets/salam_map.dart';
import 'package:salam/features/drafts/data/draft_store.dart';
import 'package:salam/features/my_reports/data/my_reports_repository.dart';
import 'package:salam/features/nearby/data/nearby_report.dart';
import 'package:salam/features/nearby/data/nearby_repository.dart';
import 'package:salam/features/notifications/data/notification_repository.dart';
import 'package:salam/features/reporting/data/category_repository.dart';
import 'package:salam/features/reporting/data/location_service.dart';
import 'package:salam/features/reporting/data/photo_camera.dart';
import 'package:salam/features/reporting/data/photo_folder.dart';
import 'package:salam/features/reporting/data/report_draft.dart';
import 'package:salam/features/reporting/data/report_repository.dart';

import 'fake_drafts.dart';
import 'fake_my_reports.dart';
import 'fake_notifications.dart';
import 'report_data.dart';
import 'test_database.dart';

/// What the server of the map does.
enum MapImages { load, fail, hang }

/// Images for the map, without the internet. Each answers at once.
class _FakeTiles extends TileProvider {
  _FakeTiles(this.fake);

  final FakeReporting fake;

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) =>
      _FakeTile(fake.mapImages);
}

class _FakeTile extends ImageProvider<_FakeTile> {
  _FakeTile(this.images);

  static final ui.Image _blank = () {
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder);
    return recorder.endRecording().toImageSync(1, 1);
  }();

  final MapImages images;

  @override
  Future<_FakeTile> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(_FakeTile key, ImageDecoderCallback decode) =>
      OneFrameImageStreamCompleter(switch (images) {
        MapImages.load => SynchronousFuture(ImageInfo(image: _blank.clone())),
        MapImages.fail => Future.error(const NetworkFailure()),
        MapImages.hang => Completer<ImageInfo>().future,
      });
}

/// The phone and the server of the reporting flow. Everything answers at once,
/// or fails as told.
class FakeReporting
    implements
        CategoryRepository,
        NearbyRepository,
        ReportRepository,
        PhotoCamera,
        PhotoFolder,
        LocationService {
  /// What was asked, in order.
  final calls = <String>[];

  var mapImages = MapImages.load;

  /// The reports of the user.
  var myReports = FakeMyReports();

  /// The drafts on the phone.
  var savedDrafts = FakeDrafts();

  /// Whether the phone has a network, after each change.
  // It lives as long as the test, also when the app restarts.
  // ignore: close_sinks
  final network = StreamController<bool>.broadcast();

  /// The news for the user.
  var notifications = FakeNotifications();

  /// The next failure of each part. None means success.
  Exception? cameraFailure;
  Exception? photoFailure;
  Exception? categoryFailure;
  Exception? locationFailure;
  Exception? nearbyFailure;
  Exception? confirmFailure;
  Exception? sendFailure;

  /// Holds the answers back until it completes.
  Completer<void>? pause;

  /// False when the user leaves the camera without a photo.
  var takesPhoto = true;
  String? lostPhoto;
  var _photos = 0;

  /// The photos in the private folder.
  final files = <String>{};
  var categories = [
    categoryJson(),
    categoryJson(
      code: 'other',
      group: 'incident',
      ar: 'حادث آخر',
      fr: 'Autre incident',
      en: 'Other incident',
    ),
    categoryJson(
      code: 'fire',
      group: 'emergency',
      ar: 'حريق',
      fr: 'Incendie',
      en: 'Fire',
    ),
  ];
  var position = const ReportPosition(LatLng(18.1, -15.9), accuracy: 12);
  var nearby = <Map<String, Object?>>[];
  var sent = sentJson();
  var isNew = true;

  /// The drafts that were sent, also those that failed.
  final drafts = <ReportDraft>[];
  void Function(double part)? progress;

  List<Override> get overrides => [
    categoryRepositoryProvider.overrideWithValue(this),
    nearbyRepositoryProvider.overrideWithValue(this),
    myReportsRepositoryProvider.overrideWithValue(myReports),
    notificationRepositoryProvider.overrideWithValue(notifications),
    reportRepositoryProvider.overrideWithValue(this),
    networkChangesProvider.overrideWith((ref) => network.stream),
    brokenDatabase,
    draftStoreProvider.overrideWithValue(savedDrafts),
    photoCameraProvider.overrideWithValue(this),
    photoFolderProvider.overrideWithValue(this),
    locationServiceProvider.overrideWithValue(this),
    mapTilesProvider.overrideWithValue(() => _FakeTiles(this)),
  ];

  Future<void> _answer(String call, [Exception? failure]) async {
    calls.add(call);
    await pause?.future;
    if (failure != null) throw failure;
  }

  @override
  Future<String?> take() async {
    await _answer('camera', cameraFailure);
    return takesPhoto ? '/cache/${++_photos}.jpg' : null;
  }

  @override
  Future<String?> recover() async => lostPhoto;

  @override
  Future<String> prepare(String source) async {
    if (photoFailure != null) throw photoFailure!;
    final photo = source.replaceFirst('/cache/', '/ready/');
    files.add(photo);
    return photo;
  }

  @override
  Future<void> delete(Iterable<String> photos) async =>
      files.removeAll(photos.toList());

  @override
  Future<List<String>> existing(Iterable<String> photos) async =>
      photos.where(files.contains).toList();

  @override
  Future<void> keepOnly(Set<String> photos) async => files.retainAll(photos);

  @override
  Future<List<Category>> readCategories() async {
    await _answer('categories', categoryFailure);
    return categories.map(Category.fromJson).toList();
  }

  @override
  Future<ReportPosition> locate({bool mayAsk = true}) async {
    await _answer(mayAsk ? 'locate' : 'locate quietly', locationFailure);
    return position;
  }

  @override
  Future<void> openSettings(LocationProblem problem) =>
      _answer('settings ${problem.name}');

  @override
  Future<List<NearbyReport>> find({
    required LatLng around,
    required int radius,
    String? category,
  }) async {
    // Read now: a test can change it while the answer is held back.
    final answer = nearby.map(NearbyReport.fromJson).toList();
    await _answer('nearby $category $radius', nearbyFailure);
    return answer;
  }

  @override
  Future<int> confirm(String id) async {
    await _answer('confirm $id', confirmFailure);
    return 3;
  }

  @override
  Future<int> withdraw(String id) async {
    await _answer('withdraw $id', confirmFailure);
    return 2;
  }

  @override
  Future<SentReport> send(
    ReportDraft draft, {
    required CancelToken cancel,
    void Function(double part)? onProgress,
  }) async {
    drafts.add(draft);
    progress = onProgress;
    await Future.any([
      _answer('send', sendFailure),
      cancel.whenCancel.then((_) => throw const CancelledFailure()),
    ]);
    return SentReport.fromJson(sent, isNew: isNew);
  }
}
