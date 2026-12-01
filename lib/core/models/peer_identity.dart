import '../formatting/app_formatters.dart';

/// One canonical description of a peer for every card in the Leader app.
/// It only formats what the API returned: empty fields stay empty.
class PeerIdentity {
  final String id;
  final String name;
  final String? avatarUrl;
  final String designation;
  final String company;
  final String city;
  final String circleName;
  final bool isVerified;
  final String level4Category;
  final int livesImpacted;

  const PeerIdentity({
    this.id = '',
    required this.name,
    this.avatarUrl,
    this.designation = '',
    this.company = '',
    this.city = '',
    this.circleName = '',
    this.isVerified = false,
    this.level4Category = '',
    this.livesImpacted = 0,
  });

  /// Builds the identity from the backend's canonical `identity` block.
  factory PeerIdentity.fromJson(Map<String, dynamic> json) {
    String text(String key) => (json[key] ?? '').toString().trim();
    final avatar = text('avatar_url');
    return PeerIdentity(
      id: text('id'),
      name: AppFormatters.displayName(text('name')),
      avatarUrl: avatar.isEmpty ? null : avatar,
      designation: AppFormatters.displayDesignation(text('designation')),
      company: text('company'),
      city: text('city'),
      circleName: text('circle_name'),
      isVerified: json['is_verified'] == true,
      level4Category: text('level4_category'),
      livesImpacted: int.tryParse((json['lives_impacted'] ?? 0).toString()) ?? 0,
    );
  }

  /// Normalising constructor for screens that only have loose fields.
  factory PeerIdentity.from({
    String id = '',
    String? name,
    String? avatarUrl,
    String? designation,
    String? company,
    String? city,
    String? circleName,
    bool isVerified = false,
    String? level4Category,
    int livesImpacted = 0,
  }) {
    final avatar = (avatarUrl ?? '').trim();
    return PeerIdentity(
      id: id.trim(),
      name: AppFormatters.displayName(name),
      avatarUrl: avatar.isEmpty ? null : avatar,
      designation: AppFormatters.displayDesignation(designation),
      company: (company ?? '').trim(),
      city: (city ?? '').trim(),
      circleName: (circleName ?? '').trim(),
      isVerified: isVerified,
      level4Category: (level4Category ?? '').trim(),
      livesImpacted: livesImpacted < 0 ? 0 : livesImpacted,
    );
  }

  /// "Designation · Company", whichever parts exist.
  String get headline => [
        if (designation.isNotEmpty) designation,
        if (company.isNotEmpty) company,
      ].join(' · ');

  /// "City · Circle", whichever parts exist.
  String get locationLine => [
        if (city.isNotEmpty) city,
        if (circleName.isNotEmpty) circleName,
      ].join(' · ');
}
