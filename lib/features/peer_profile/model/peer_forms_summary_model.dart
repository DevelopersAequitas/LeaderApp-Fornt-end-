/// One form a Peer submits in the Peers Global app (visitor registration,
/// certification, speaker application, ...) with its review counts, from
/// `GET /leader/members/{id}/forms-summary`.
class PeerFormSummaryModel {
  final String key;
  final String label;
  final int total;
  final int pending;
  final int approved;
  final int rejected;
  final int other;

  /// How this form is scored (coins / lives), as configured on the backend.
  final String scoring;

  const PeerFormSummaryModel({
    required this.key,
    required this.label,
    this.total = 0,
    this.pending = 0,
    this.approved = 0,
    this.rejected = 0,
    this.other = 0,
    this.scoring = '',
  });

  static int _int(dynamic v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;

  factory PeerFormSummaryModel.fromJson(Map<String, dynamic> json) {
    return PeerFormSummaryModel(
      key: (json['key'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
      total: _int(json['total']),
      pending: _int(json['pending']),
      approved: _int(json['approved']),
      rejected: _int(json['rejected']),
      other: _int(json['other']),
      scoring: (json['scoring'] ?? '').toString(),
    );
  }

  /// Parses the endpoint payload (`{forms: [...]}`) or a bare list.
  static List<PeerFormSummaryModel> listFromJson(dynamic json) {
    final raw = json is Map ? json['forms'] : json;
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((m) => PeerFormSummaryModel.fromJson(Map<String, dynamic>.from(m)))
        .where((f) => f.key.isNotEmpty && f.label.isNotEmpty)
        .toList();
  }
}
