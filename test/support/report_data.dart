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
