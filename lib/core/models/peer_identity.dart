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

  const PeerIdentity({
    this.id = '',
    required this.name,
    this.avatarUrl,
    this.designation = '',
    this.company = '',
    this.city = '',
    this.circleName = '',
    this.isVerified = false,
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
