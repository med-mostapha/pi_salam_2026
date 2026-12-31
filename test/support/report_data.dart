/// The answers of the server about reports, as in
/// `pi_srv/apps/reports/serializers.py`.
Map<String, Object?> categoryJson({
  String code = 'pothole',
  String group = 'road',
  String ar = 'حفرة في الطريق',
  String fr = 'Nid-de-poule',
  String en = 'Pothole',
  int duplicateRadius = 30,
}) => {
  'id': '6d0a1a64-7f43-4f6c-8b4a-3f1a1c2b0001',
  'code': code,
  'group': group,
  'name_fr': fr,
  'name_ar': ar,
  'name_en': en,
  'severity': 2,
  'response_hours': 168,
  'duplicate_radius': duplicateRadius,
  'emergency_phone': '',
  'is_active': true,
};

Map<String, Object?> nearbyJson({
  String id = 'report-1',
  String status = 'verified',
  String description = 'A deep hole',
  int distance = 12,
  int confirmationCount = 2,
  bool isMine = false,
  bool isConfirmedByMe = false,
}) => {
  'id': id,
  'category': {
    'id': '6d0a1a64-7f43-4f6c-8b4a-3f1a1c2b0001',
    'code': 'pothole',
    'group': 'road',
    'name_fr': 'Nid-de-poule',
    'name_ar': 'حفرة في الطريق',
    'name_en': 'Pothole',
  },
  'description': description,
  'latitude': 18.0866,
  'longitude': -15.975,
  'distance': distance,
  'status': status,
  'confirmation_count': confirmationCount,
  'cover': null,
  'is_mine': isMine,
  'is_confirmed_by_me': isConfirmedByMe,
  'created_at': '2026-12-31T10:20:30.123456Z',
};

/// The answer to a report that was sent.
Map<String, Object?> sentJson({String? duplicateOf}) => {
  'id': 'report-9',
  'reference': 'BLG-7K2M9QXA',
  'status': duplicateOf == null ? 'submitted' : 'verified',
  'duplicate_of': duplicateOf,
};
