import '../../../../core/utils/date_time_utils.dart';
import 'peer_forms_summary_model.dart';
import 'peer_profile_sections_model.dart';

export 'peer_forms_summary_model.dart';
/// Model representing a P2P or circle meeting item in peer profile.
class PeerMeetingModel {
  final String id;
  final String day;
  final String month;
  final String title;
  final String timeLocation;
  final String status;
  final String type;

  const PeerMeetingModel({
    this.id = '',
    required this.day,
    required this.month,
    required this.title,
    required this.timeLocation,
    required this.status,
    this.type = 'P2P Meeting',
  });

  factory PeerMeetingModel.fromJson(Map<String, dynamic> json) {
    return PeerMeetingModel(
      id: json['id']?.toString() ?? '',
      day: json['day'] as String? ?? '',
      month: json['month'] as String? ?? '',
      title: json['title'] as String? ?? 'P2P Meeting',
      timeLocation: json['time_location'] as String? ?? json['location'] as String? ?? '',
      status: json['status'] as String? ?? 'Confirmed',
      type: json['type'] as String? ?? 'P2P Meeting',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'day': day,
        'month': month,
        'title': title,
        'time_location': timeLocation,
        'status': status,
        'type': type,
      };
}

/// Model representing a peer's recent activity item.
class PeerActivityModel {
  final String id;
  final String iconType;
  final String title;
  final String subtitle;
  final String time;

  const PeerActivityModel({
    this.id = '',
    required this.iconType,
    required this.title,
    required this.subtitle,
    required this.time,
  });

  factory PeerActivityModel.fromJson(Map<String, dynamic> json) {
    return PeerActivityModel(
      id: json['id']?.toString() ?? '',
      iconType: json['icon_type'] as String? ?? 'speaker',
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      time: json['created_at'] as String? ?? json['time'] as String? ?? 'Just now',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'icon_type': iconType,
        'title': title,
        'subtitle': subtitle,
        'created_at': time,
      };
}

/// Model representing a testimonial written for or received by the peer.
class PeerTestimonialModel {
  final String id;
  final String authorName;
  final String authorInitials;
  final String subtitle;
  final int rating;
  final String content;
  final String date;

  const PeerTestimonialModel({
    this.id = '',
    required this.authorName,
    required this.authorInitials,
    required this.subtitle,
    required this.rating,
    required this.content,
    this.date = '',
  });

  factory PeerTestimonialModel.fromJson(Map<String, dynamic> json) {
    String author = '';
    final rawAuthor = json['author_name'] ?? json['author'] ?? json['from_name'];
    if (rawAuthor is Map) {
      author = rawAuthor['name']?.toString() ?? rawAuthor['author_name']?.toString() ?? '';
    } else if (rawAuthor is String) {
      author = rawAuthor;
    }

    String subtitle = '';
    final rawSub = json['subtitle'] ?? json['author_role'] ?? json['from_company'] ?? json['circle_name'];
    if (rawSub is Map) {
      subtitle = rawSub['name']?.toString() ?? rawSub['role']?.toString() ?? rawSub['company']?.toString() ?? '';
    } else if (rawSub is String) {
      subtitle = rawSub;
    }

    String initials = json['author_initials']?.toString() ?? '';
    if (initials.isEmpty && author.isNotEmpty) {
      final nameParts = author.trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
      initials = nameParts.length > 1
          ? '${nameParts[0][0]}${nameParts[1][0]}'.toUpperCase()
          : (author.length >= 2 ? author.substring(0, 2).toUpperCase() : author.toUpperCase());
    }

    int ratingVal = 5;
    if (json['rating'] != null) {
      if (json['rating'] is num) {
        ratingVal = (json['rating'] as num).toInt();
      } else {
        ratingVal = int.tryParse(json['rating'].toString()) ?? 5;
      }
    }

    return PeerTestimonialModel(
      id: json['id']?.toString() ?? '',
      authorName: author.isNotEmpty ? author : 'Circle Peer',
      authorInitials: initials.isNotEmpty ? initials : 'P',
      subtitle: subtitle,
      rating: ratingVal,
      content: json['content'] as String? ?? json['message'] as String? ?? '',
      date: json['date'] as String? ?? json['created_at'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'author_name': authorName,
        'author_initials': authorInitials,
        'subtitle': subtitle,
        'rating': rating,
        'content': content,
        'date': date,
      };
}

/// Model representing a responder or introduced peer in a collaboration response.
class PeerCollaborationResponderModel {
  final String id;
  final String name;
  final String displayName;
  final String companyName;
  final String designation;
  final String avatarUrl;

  const PeerCollaborationResponderModel({
    this.id = '',
    this.name = '',
    this.displayName = '',
    this.companyName = '',
    this.designation = '',
    this.avatarUrl = '',
  });

  String get effectiveName => displayName.isNotEmpty
      ? displayName
      : (name.isNotEmpty ? name : 'Peer');

  factory PeerCollaborationResponderModel.fromJson(Map<String, dynamic> json) {
    return PeerCollaborationResponderModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      displayName: json['display_name']?.toString() ?? json['name']?.toString() ?? '',
      companyName: json['company_name']?.toString() ?? json['company']?.toString() ?? '',
      designation: json['designation']?.toString() ?? json['role']?.toString() ?? '',
      avatarUrl: json['avatar_url']?.toString() ?? json['avatar']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'display_name': displayName,
        'company_name': companyName,
        'designation': designation,
        'avatar_url': avatarUrl,
      };
}

/// Model representing a response submitted by a peer for a collaboration ask.
class PeerCollaborationResponseModel {
  final String id;
  final String responseId;
  final String status;
  final String statusLabel;
  final String responseType;
  final String message;
  final String respondedAt;
  final String createdAt;
  final PeerCollaborationResponderModel? responder;
  final PeerCollaborationResponderModel? introducedPeer;

  const PeerCollaborationResponseModel({
    this.id = '',
    this.responseId = '',
    this.status = 'pending',
    this.statusLabel = 'Pending',
    this.responseType = 'can_help_directly',
    this.message = '',
    this.respondedAt = '',
    this.createdAt = '',
    this.responder,
    this.introducedPeer,
  });

  String get displayResponseType {
    if (responseType.isEmpty) return 'Response';
    final formatted = responseType.replaceAll('_', ' ');
    return formatted.split(' ').map((word) {
      if (word.isEmpty) return '';
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }

  factory PeerCollaborationResponseModel.fromJson(Map<String, dynamic> json) {
    final statusStr = json['status']?.toString() ?? 'pending';
    final statusLabelStr = json['status_label']?.toString() ??
        (statusStr.isNotEmpty ? statusStr[0].toUpperCase() + statusStr.substring(1) : 'Pending');

    return PeerCollaborationResponseModel(
      id: json['id']?.toString() ?? '',
      responseId: json['response_id']?.toString() ?? json['id']?.toString() ?? '',
      status: statusStr,
      statusLabel: statusLabelStr,
      responseType: json['response_type']?.toString() ?? 'can_help_directly',
      message: json['message']?.toString() ?? '',
      respondedAt: json['responded_at']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
      responder: (json['responder'] is Map)
          ? PeerCollaborationResponderModel.fromJson(Map<String, dynamic>.from(json['responder'] as Map))
          : null,
      introducedPeer: (json['introduced_peer'] is Map)
          ? PeerCollaborationResponderModel.fromJson(Map<String, dynamic>.from(json['introduced_peer'] as Map))
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'response_id': responseId,
        'status': status,
        'status_label': statusLabel,
        'response_type': responseType,
        'message': message,
        'responded_at': respondedAt,
        'created_at': createdAt,
        'responder': responder?.toJson(),
        'introduced_peer': introducedPeer?.toJson(),
      };
}

/// Model representing a peer collaboration project/initiative.
class PeerCollaborationItemModel {
  final String id;
  final String flowId;
  final String flowCode;
  final String flowName;
  final String typeId;
  final String categoryName;
  final String title;
  final String description;
  final String status;
  final String statusLabel;
  final int responsesCount;
  final int matchesCount;
  final String authorId;
  final String authorName;
  final String authorDisplayName;
  final String authorCompany;
  final String authorAvatarUrl;
  final String createdAt;
  final String bring;
  final String need;
  final List<PeerCollaborationResponseModel>? responses;
  final PeerCollaborationResponderModel? acceptedPeer;

  List<PeerCollaborationResponseModel> get responsesList => responses ?? const [];

  const PeerCollaborationItemModel({
    String? id,
    String? flowId,
    String? flowCode,
    String? flowName,
    String? typeId,
    String? categoryName,
    String? title,
    String? description,
    String? status,
    String? statusLabel,
    int? responsesCount,
    int? matchesCount,
    String? authorId,
    String? authorName,
    String? authorDisplayName,
    String? authorCompany,
    String? authorAvatarUrl,
    String? createdAt,
    String? bring,
    String? need,
    List<PeerCollaborationResponseModel>? responses,
    this.acceptedPeer,
    // Legacy support parameters
    String? type,
    String? partnerName,
    String? partnerRole,
    String? partnerCircle,
    String? partnerAvatarUrl,
    String? date,
    String? goal,
  })  : id = id ?? '',
        flowId = flowId ?? '',
        flowCode = flowCode ?? 'collaboration',
        flowName = flowName ?? 'Find a Collaborator',
        typeId = typeId ?? '',
        categoryName = categoryName ?? type ?? 'Joint Venture',
        title = title ?? 'Collaboration Project',
        description = description ?? goal ?? '',
        status = status ?? 'open',
        statusLabel = statusLabel ?? 'Open',
        responsesCount = responsesCount ?? (responses?.length ?? 0),
        matchesCount = matchesCount ?? 0,
        authorId = authorId ?? '',
        authorName = authorName ?? partnerName ?? '',
        authorDisplayName = authorDisplayName ?? partnerName ?? authorName ?? '',
        authorCompany = authorCompany ?? partnerRole ?? '',
        authorAvatarUrl = authorAvatarUrl ?? partnerAvatarUrl ?? '',
        createdAt = createdAt ?? date ?? '',
        bring = bring ?? '',
        need = need ?? '',
        responses = responses ?? const [];

  // Backward-compatible and convenience getters
  String get type => categoryName.isNotEmpty ? categoryName : (flowName.isNotEmpty ? flowName : 'Collaboration');
  String get goal => description;
  String get partnerName => authorDisplayName.isNotEmpty
      ? authorDisplayName
      : (authorName.isNotEmpty ? authorName : 'Peer Collaborator');
  String get partnerRole => authorCompany;
  String get partnerCircle => '';
  String get partnerAvatarUrl => authorAvatarUrl;
  String get date => createdAt;

  factory PeerCollaborationItemModel.fromJson(Map<String, dynamic> json) {
    final authorMap = (json['author'] is Map)
        ? (json['author'] as Map)
        : ((json['user'] is Map) ? (json['user'] as Map) : null);

    final statusStr = json['status']?.toString() ?? 'open';
    final statusLabelStr = json['status_label']?.toString() ??
        (statusStr.isNotEmpty ? statusStr[0].toUpperCase() + statusStr.substring(1) : 'Open');

    int parseInt(dynamic val) {
      if (val is int) return val;
      if (val is num) return val.toInt();
      if (val is String) return int.tryParse(val) ?? 0;
      return 0;
    }

    final responsesList = <PeerCollaborationResponseModel>[];
    if (json['responses'] is List) {
      for (final r in json['responses'] as List) {
        if (r is Map) {
          responsesList.add(PeerCollaborationResponseModel.fromJson(Map<String, dynamic>.from(r)));
        }
      }
    }

    PeerCollaborationResponderModel? acceptedPeerObj;
    if (json['accepted_peer'] is Map) {
      acceptedPeerObj =
          PeerCollaborationResponderModel.fromJson(Map<String, dynamic>.from(json['accepted_peer'] as Map));
    }

    return PeerCollaborationItemModel(
      id: json['id']?.toString() ?? '',
      flowId: json['flow_id']?.toString() ?? '',
      flowCode: json['flow_code']?.toString() ?? 'collaboration',
      flowName: json['flow_name']?.toString() ?? 'Find a Collaborator',
      typeId: json['type_id']?.toString() ?? '',
      categoryName: json['category_name']?.toString() ??
          json['type']?.toString() ??
          json['collaboration_type']?.toString() ??
          'Joint Venture',
      title: json['title']?.toString() ?? json['name']?.toString() ?? 'Collaboration Project',
      description: json['description']?.toString() ?? json['goal']?.toString() ?? '',
      status: statusStr,
      statusLabel: statusLabelStr,
      responsesCount: parseInt(json['responses_count'] ?? responsesList.length),
      matchesCount: parseInt(json['matches_count']),
      authorId: authorMap?['id']?.toString() ?? '',
      authorName: authorMap?['name']?.toString() ??
          json['partner_name']?.toString() ??
          json['collaborator_name']?.toString() ??
          '',
      authorDisplayName: authorMap?['display_name']?.toString() ??
          authorMap?['name']?.toString() ??
          json['partner_name']?.toString() ??
          '',
      authorCompany: authorMap?['company_name']?.toString() ??
          json['partner_role']?.toString() ??
          json['partner_company']?.toString() ??
          '',
      authorAvatarUrl: authorMap?['avatar_url']?.toString() ??
          json['partner_avatar_url']?.toString() ??
          '',
      createdAt: json['created_at']?.toString() ?? json['date']?.toString() ?? '',
      bring: json['bring']?.toString() ?? json['collaboration_bring']?.toString() ?? '',
      need: json['need']?.toString() ?? json['collaboration_need']?.toString() ?? '',
      responses: responsesList,
      acceptedPeer: acceptedPeerObj,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'flow_id': flowId,
        'flow_code': flowCode,
        'flow_name': flowName,
        'type_id': typeId,
        'category_name': categoryName,
        'title': title,
        'description': description,
        'status': status,
        'status_label': statusLabel,
        'responses_count': responsesCount,
        'matches_count': matchesCount,
        'author': {
          'id': authorId,
          'name': authorName,
          'display_name': authorDisplayName,
          'company_name': authorCompany,
          'avatar_url': authorAvatarUrl,
        },
        'created_at': createdAt,
        'bring': bring,
        'need': need,
        'responses': (responses ?? const []).map((r) => r.toJson()).toList(),
        'accepted_peer': acceptedPeer?.toJson(),
      };
}

/// Comprehensive model encompassing all details, metrics, milestones, and lists for a peer profile.
class PeerProfileDetailModel {
  final String bio;
  final String birthday;
  final String anniversary;
  final String joinedDate;
  final String dealsClosed;
  final String dealsGiven;
  final String dealsReceived;
  final int referralsGiven;
  final int referralsReceived;
  final int p2pSessions;
  final int coinsEarned;
  final String attendanceRate;
  final int impactCount;
  final int introducedPeersCount;
  final int collaborationsCount;
  final List<String> tags;
  final String? phone;
  final String? email;
  final String? whatsapp;
  final String? linkedin;
  final List<PeerMeetingModel> meetings;
  final List<PeerActivityModel> activities;
  final List<PeerTestimonialModel> testimonials;
  final List<PeerPostModel> posts;
  final List<PeerCollaborationItemModel> collaborations;
  final PeerSubscriptionModel? appSubscription;
  final PeerCircleSubscriptionModel? circleSubscription;
  final PeerIdentityHeaderModel? identity;
  final PeerBusinessInfoModel? business;
  final PeerOrganizationInfoModel? organization;
  final PeerLeadershipHistoryModel? leadership;
  final PeerCollaborationGrowthModel? collaborationsInfo;
  final PeerLifeImpactSummaryModel? lifeImpact;
  final PeerPerformanceInfoModel? performance;
  final PeerComplianceInfoModel? compliance;
  final List<PeerTimelineEventModel> timeline;

  /// Forms submitted in the Peers Global app, with review counts.
  final List<PeerFormSummaryModel> formsSummary;

  const PeerProfileDetailModel({
    this.formsSummary = const [],
    this.bio = '',
    this.birthday = '',
    this.anniversary = '',
    this.joinedDate = '',
    this.dealsClosed = '₹0',
    this.dealsGiven = '₹0',
    this.dealsReceived = '₹0',
    this.referralsGiven = 0,
    this.referralsReceived = 0,
    this.p2pSessions = 0,
    this.coinsEarned = 0,
    this.attendanceRate = '',
    this.impactCount = 0,
    this.introducedPeersCount = 0,
    this.collaborationsCount = 0,
    this.tags = const [],
    this.phone,
    this.email,
    this.whatsapp,
    this.linkedin,
    this.meetings = const [],
    this.activities = const [],
    this.testimonials = const [],
    this.posts = const [],
    this.collaborations = const [],
    this.appSubscription,
    this.circleSubscription,
    this.identity,
    this.business,
    this.organization,
    this.leadership,
    this.collaborationsInfo,
    this.lifeImpact,
    this.performance,
    this.compliance,
    this.timeline = const [],
  });

  factory PeerProfileDetailModel.fromJson(Map<String, dynamic> json) {
    final meetingsList = <PeerMeetingModel>[];
    if (json['meetings'] is List) {
      for (final m in json['meetings']) {
        if (m is Map<String, dynamic>) {
          meetingsList.add(PeerMeetingModel.fromJson(m));
        } else if (m is Map) {
          meetingsList.add(PeerMeetingModel.fromJson(Map<String, dynamic>.from(m)));
        }
      }
    }

    final activitiesList = <PeerActivityModel>[];
    if (json['activities'] is List) {
      for (final a in json['activities']) {
        if (a is Map<String, dynamic>) {
          activitiesList.add(PeerActivityModel.fromJson(a));
        } else if (a is Map) {
          activitiesList.add(PeerActivityModel.fromJson(Map<String, dynamic>.from(a)));
        }
      }
    }

    final testimonialsList = <PeerTestimonialModel>[];
    if (json['testimonials'] is List) {
      for (final t in json['testimonials']) {
        if (t is Map<String, dynamic>) {
          testimonialsList.add(PeerTestimonialModel.fromJson(t));
        } else if (t is Map) {
          testimonialsList.add(PeerTestimonialModel.fromJson(Map<String, dynamic>.from(t)));
        }
      }
    }

    final tagsList = <String>[];
    if (json['tags'] is List) {
      for (final t in json['tags']) {
        if (t != null && t.toString().isNotEmpty) {
          tagsList.add(t.toString());
        }
      }
    }

    final contact = json['contact'] is Map
        ? (json['contact'] as Map)
        : ((json['data'] is Map && (json['data'] as Map)['contact'] is Map)
            ? ((json['data'] as Map)['contact'] as Map)
            : null);

    final dataMap = json['data'] is Map ? (json['data'] as Map) : null;
    final metrics = json['metrics'] is Map
        ? (json['metrics'] as Map)
        : (dataMap?['metrics'] is Map
            ? (dataMap!['metrics'] as Map)
            : null);

    int parseInt(List<String> keys) {
      for (final key in keys) {
        final val = (metrics != null ? metrics[key] : null) ??
            (dataMap != null ? dataMap[key] : null) ??
            json[key];
        if (val == null) continue;
        if (val is int) return val;
        if (val is num) return val.toInt();
        if (val is String) {
          final parsed = int.tryParse(val.replaceAll(',', '').trim());
          if (parsed != null) return parsed;
        }
        if (val is List) return val.length;
      }
      return 0;
    }

    String parseString(List<String> keys, {String fallback = ''}) {
      for (final key in keys) {
        final val = (metrics != null ? metrics[key] : null) ??
            (dataMap != null ? dataMap[key] : null) ??
            json[key];
        if (val == null) continue;
        final str = val.toString().trim();
        if (str.isNotEmpty && str != 'null') return str;
      }
      return fallback;
    }

    final postsList = <PeerPostModel>[];
    if (json['posts'] is List) {
      for (final p in json['posts']) {
        if (p is Map<String, dynamic>) {
          postsList.add(PeerPostModel.fromJson(p));
        } else if (p is Map) {
          postsList.add(PeerPostModel.fromJson(Map<String, dynamic>.from(p)));
        }
      }
    }

    final subsMap = (json['subscriptions'] is Map)
        ? (json['subscriptions'] as Map)
        : ((dataMap?['subscriptions'] is Map)
            ? (dataMap!['subscriptions'] as Map)
            : null);

    PeerSubscriptionModel? appSub;
    if (subsMap != null) {
      if (subsMap['app_subscription'] is Map) {
        appSub = PeerSubscriptionModel.fromJson(
          Map<String, dynamic>.from(subsMap['app_subscription'] as Map),
        );
      } else if (subsMap['app_subscriptions'] is List &&
          (subsMap['app_subscriptions'] as List).isNotEmpty &&
          (subsMap['app_subscriptions'] as List).first is Map) {
        appSub = PeerSubscriptionModel.fromJson(
          Map<String, dynamic>.from((subsMap['app_subscriptions'] as List).first as Map),
        );
      }
    }

    PeerCircleSubscriptionModel? circleSub;
    if (subsMap != null) {
      if (subsMap['circle_subscription'] is Map) {
        circleSub = PeerCircleSubscriptionModel.fromJson(
          Map<String, dynamic>.from(subsMap['circle_subscription'] as Map),
        );
      } else if (subsMap['circle_subscriptions'] is List &&
          (subsMap['circle_subscriptions'] as List).isNotEmpty &&
          (subsMap['circle_subscriptions'] as List).first is Map) {
        circleSub = PeerCircleSubscriptionModel.fromJson(
          Map<String, dynamic>.from((subsMap['circle_subscriptions'] as List).first as Map),
        );
      }
    }

    final root = dataMap ?? json;
    final identityObj = root['identity'] is Map
        ? PeerIdentityHeaderModel.fromJson(
            Map<String, dynamic>.from(root['identity'] as Map),
          )
        : null;
    final businessObj = root['business'] is Map
        ? PeerBusinessInfoModel.fromJson(
            Map<String, dynamic>.from(root['business'] as Map),
          )
        : null;
    final organizationObj = root['organization'] is Map
        ? PeerOrganizationInfoModel.fromJson(
            Map<String, dynamic>.from(root['organization'] as Map),
          )
        : null;
    final leadershipObj = root['leadership'] is Map
        ? PeerLeadershipHistoryModel.fromJson(
            Map<String, dynamic>.from(root['leadership'] as Map),
          )
        : null;
    final collabGrowthObj = root['collaborations'] is Map
        ? PeerCollaborationGrowthModel.fromJson(
            Map<String, dynamic>.from(root['collaborations'] as Map),
          )
        : null;
    final lifeImpactObj = root['life_impact'] is Map
        ? PeerLifeImpactSummaryModel.fromJson(
            Map<String, dynamic>.from(root['life_impact'] as Map),
          )
        : null;
    final performanceObj = root['performance'] is Map
        ? PeerPerformanceInfoModel.fromJson(
            Map<String, dynamic>.from(root['performance'] as Map),
          )
        : null;
    final complianceObj = root['compliance'] is Map
        ? PeerComplianceInfoModel.fromJson(
            Map<String, dynamic>.from(root['compliance'] as Map),
          )
        : null;
    final timelineList = root['timeline'] is List
        ? (root['timeline'] as List)
            .whereType<Map>()
            .map(
              (e) =>
                  PeerTimelineEventModel.fromJson(Map<String, dynamic>.from(e)),
            )
            .toList()
        : const <PeerTimelineEventModel>[];

    return PeerProfileDetailModel(
      bio: parseString(['bio', 'about']),
      birthday: parseString(['birthday', 'birth_date', 'date_of_birth']),
      anniversary: parseString(['anniversary', 'anniversary_date']),
      joinedDate: parseString(['joined_date', 'created_at', 'joined_at']),
      dealsClosed: parseString(['deals_closed', 'closed_deals', 'total_deals_value']),
      dealsGiven: parseString(['deals_given', 'given_deals']),
      dealsReceived: parseString(['deals_received', 'received_deals']),
      referralsGiven: parseInt(['referrals_given', 'given_referrals', 'referral_given_count']),
      referralsReceived: parseInt(['referrals_received', 'received_referrals', 'referral_received_count']),
      p2pSessions: parseInt(['p2p_sessions', 'p2p_meetings', 'p2p_count', 'p2p_meeting_count', 'p2p']),
      coinsEarned: parseInt(['coins_earned', 'coins', 'total_coins', 'coins_count']),
      attendanceRate: parseString(['attendance_rate', 'attendance_percentage']),
      impactCount: parseInt([
        'life_impacted_count',
        'life_impact',
        'lives_impacted_count',
        'lives_impacted',
        'impact_score',
        'impact_count',
        'impact',
        'impacts',
        'lives',
      ]),
      introducedPeersCount: parseInt([
        'introduced_peers_count',
        'members_introduced_count',
        'peers_introduced_count',
        'introduced_peers',
        'members_introduced',
        'peers_introduced',
        'introduced_peers_list',
      ]),
      collaborationsCount: collabGrowthObj != null
          ? collabGrowthObj.collaborationAsksCount
          : parseInt([
              'collaborations_count',
              'collaborations',
              'total_collaborations',
              'collaborations_closed',
            ]),
      tags: tagsList,
      phone: contact?['phone']?.toString() ?? parseString(['phone', 'mobile']),
      email: contact?['email']?.toString() ?? parseString(['email']),
      whatsapp: contact?['whatsapp']?.toString() ?? parseString(['whatsapp']),
      linkedin: contact?['linkedin']?.toString() ?? parseString(['linkedin']),
      meetings: meetingsList,
      activities: activitiesList,
      testimonials: testimonialsList,
      posts: postsList,
      collaborations: const [],
      appSubscription: appSub,
      circleSubscription: circleSub,
      identity: identityObj,
      business: businessObj,
      organization: organizationObj,
      leadership: leadershipObj,
      collaborationsInfo: collabGrowthObj,
      lifeImpact: lifeImpactObj,
      performance: performanceObj,
      compliance: complianceObj,
      timeline: timelineList,
    );
  }

  PeerProfileDetailModel copyWith({
    String? bio,
    String? birthday,
    String? anniversary,
    String? joinedDate,
    String? dealsClosed,
    String? dealsGiven,
    String? dealsReceived,
    int? referralsGiven,
    int? referralsReceived,
    int? p2pSessions,
    int? coinsEarned,
    String? attendanceRate,
    int? impactCount,
    int? introducedPeersCount,
    int? collaborationsCount,
    List<String>? tags,
    String? phone,
    String? email,
    String? whatsapp,
    String? linkedin,
    List<PeerMeetingModel>? meetings,
    List<PeerActivityModel>? activities,
    List<PeerTestimonialModel>? testimonials,
    List<PeerPostModel>? posts,
    List<PeerCollaborationItemModel>? collaborations,
    PeerSubscriptionModel? appSubscription,
    PeerCircleSubscriptionModel? circleSubscription,
    PeerIdentityHeaderModel? identity,
    PeerBusinessInfoModel? business,
    PeerOrganizationInfoModel? organization,
    PeerLeadershipHistoryModel? leadership,
    PeerCollaborationGrowthModel? collaborationsInfo,
    PeerLifeImpactSummaryModel? lifeImpact,
    PeerPerformanceInfoModel? performance,
    PeerComplianceInfoModel? compliance,
    List<PeerTimelineEventModel>? timeline,
    List<PeerFormSummaryModel>? formsSummary,
  }) {
    return PeerProfileDetailModel(
      formsSummary: formsSummary ?? this.formsSummary,
      bio: bio ?? this.bio,
      birthday: birthday ?? this.birthday,
      anniversary: anniversary ?? this.anniversary,
      joinedDate: joinedDate ?? this.joinedDate,
      dealsClosed: dealsClosed ?? this.dealsClosed,
      dealsGiven: dealsGiven ?? this.dealsGiven,
      dealsReceived: dealsReceived ?? this.dealsReceived,
      referralsGiven: referralsGiven ?? this.referralsGiven,
      referralsReceived: referralsReceived ?? this.referralsReceived,
      p2pSessions: p2pSessions ?? this.p2pSessions,
      coinsEarned: coinsEarned ?? this.coinsEarned,
      attendanceRate: attendanceRate ?? this.attendanceRate,
      impactCount: impactCount ?? this.impactCount,
      introducedPeersCount: introducedPeersCount ?? this.introducedPeersCount,
      collaborationsCount: collaborationsCount ?? this.collaborationsCount,
      tags: tags ?? this.tags,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      whatsapp: whatsapp ?? this.whatsapp,
      linkedin: linkedin ?? this.linkedin,
      meetings: meetings ?? this.meetings,
      activities: activities ?? this.activities,
      testimonials: testimonials ?? this.testimonials,
      posts: posts ?? this.posts,
      collaborations: collaborations ?? this.collaborations,
      appSubscription: appSubscription ?? this.appSubscription,
      circleSubscription: circleSubscription ?? this.circleSubscription,
      identity: identity ?? this.identity,
      business: business ?? this.business,
      organization: organization ?? this.organization,
      leadership: leadership ?? this.leadership,
      collaborationsInfo: collaborationsInfo ?? this.collaborationsInfo,
      lifeImpact: lifeImpact ?? this.lifeImpact,
      performance: performance ?? this.performance,
      compliance: compliance ?? this.compliance,
      timeline: timeline ?? this.timeline,
    );
  }

  Map<String, dynamic> toJson() => {
        'bio': bio,
        'birthday': birthday,
        'anniversary': anniversary,
        'joined_date': joinedDate,
        'deals_closed': dealsClosed,
        'deals_given': dealsGiven,
        'deals_received': dealsReceived,
        'referrals_given': referralsGiven,
        'referrals_received': referralsReceived,
        'p2p_sessions': p2pSessions,
        'coins_earned': coinsEarned,
        'attendance_rate': attendanceRate,
        'impact_count': impactCount,
        'introduced_peers_count': introducedPeersCount,
        'collaborations_count': collaborationsCount,
        'tags': tags,
        'phone': phone,
        'email': email,
        'whatsapp': whatsapp,
        'linkedin': linkedin,
        'meetings': meetings.map((m) => m.toJson()).toList(),
        'activities': activities.map((a) => a.toJson()).toList(),
        'testimonials': testimonials.map((t) => t.toJson()).toList(),
        'collaborations': collaborations.map((c) => c.toJson()).toList(),
      };
}

/// Model representing a member badge.
class PeerBadgeModel {
  final String id;
  final String badgeId;
  final String badgeName;
  final String badgeDescription;
  final String badgeImage;
  final String badgeType;
  final String milestoneType;
  final int requiredCount;
  final int achievedCount;
  final String? earnedAt;

  const PeerBadgeModel({
    this.id = '',
    this.badgeId = '',
    this.badgeName = '',
    this.badgeDescription = '',
    this.badgeImage = '',
    this.badgeType = '',
    this.milestoneType = '',
    this.requiredCount = 0,
    this.achievedCount = 0,
    this.earnedAt,
  });

  factory PeerBadgeModel.fromJson(Map<String, dynamic> json) {
    return PeerBadgeModel(
      id: json['id']?.toString() ?? '',
      badgeId: json['badge_id']?.toString() ?? json['id']?.toString() ?? '',
      badgeName: json['badge_name']?.toString() ?? json['name']?.toString() ?? '',
      badgeDescription: json['badge_description']?.toString() ?? json['description']?.toString() ?? '',
      badgeImage: json['badge_image']?.toString() ?? json['image']?.toString() ?? '',
      badgeType: json['badge_type']?.toString() ?? json['type']?.toString() ?? '',
      milestoneType: json['milestone_type']?.toString() ?? '',
      requiredCount: json['required_count'] as int? ?? (int.tryParse(json['required_count']?.toString() ?? '0') ?? 0),
      achievedCount: json['achieved_count'] as int? ?? (int.tryParse(json['achieved_count']?.toString() ?? '0') ?? 0),
      earnedAt: json['earned_at']?.toString(),
    );
  }
}

class PeerSubscriptionModel {
  final String planName;
  final String price;
  final String status;
  final String startDate;
  final String endDate;
  final int daysLeft;

  const PeerSubscriptionModel({
    this.planName = 'App Pro Plan',
    this.price = '₹0',
    this.status = 'active',
    this.startDate = '',
    this.endDate = '',
    this.daysLeft = 0,
  });

  factory PeerSubscriptionModel.fromJson(Map<String, dynamic> json) {
    final rawPrice = json['price'] ?? json['amount'];
    String priceStr = '₹0';
    if (rawPrice != null) {
      final str = rawPrice.toString().trim();
      if (str.isNotEmpty && str != 'null') {
        priceStr = str.startsWith('₹') ? str : '₹$str';
      }
    }

    final rawStatus = json['status']?.toString().trim();
    final statusStr = (rawStatus != null && rawStatus.isNotEmpty && rawStatus != 'null')
        ? rawStatus
        : 'active';

    final start = json['start_date'] ?? json['starts_at'] ?? json['started_at'] ?? json['startdate'];
    final end = json['end_date'] ?? json['ends_at'] ?? json['expires_at'] ?? json['enddate'];

    int daysLeftVal = 0;
    if (json['days_left'] != null) {
      if (json['days_left'] is num) {
        daysLeftVal = (json['days_left'] as num).toInt();
      } else {
        daysLeftVal = int.tryParse(json['days_left'].toString()) ?? 0;
      }
    }

    return PeerSubscriptionModel(
      planName: json['plan_name']?.toString() ?? json['plan']?.toString() ?? 'App Membership',
      price: priceStr,
      status: statusStr,
      startDate: start?.toString() ?? '',
      endDate: end?.toString() ?? '',
      daysLeft: daysLeftVal,
    );
  }
}

class PeerCircleSubscriptionModel {
  final String circleName;
  final String amount;
  final String status;
  final String startDate;
  final String endDate;
  final int daysLeft;

  const PeerCircleSubscriptionModel({
    this.circleName = 'Primary Circle',
    this.amount = '₹0',
    this.status = 'active',
    this.startDate = '',
    this.endDate = '',
    this.daysLeft = 0,
  });

  factory PeerCircleSubscriptionModel.fromJson(Map<String, dynamic> json) {
    final rawAmount = json['amount'] ?? json['paid_amount'] ?? json['price'];
    String amountStr = '₹0';
    if (rawAmount != null) {
      final str = rawAmount.toString().trim();
      if (str.isNotEmpty && str != 'null') {
        amountStr = str.startsWith('₹') ? str : '₹$str';
      }
    }

    final rawStatus = json['status']?.toString().trim();
    final statusStr = (rawStatus != null && rawStatus.isNotEmpty && rawStatus != 'null')
        ? rawStatus
        : 'active';

    final start = json['start_date'] ?? json['starts_at'] ?? json['started_at'] ?? json['startdate'];
    final end = json['end_date'] ?? json['ends_at'] ?? json['expires_at'] ?? json['enddate'];

    int daysLeftVal = 0;
    if (json['days_left'] != null) {
      if (json['days_left'] is num) {
        daysLeftVal = (json['days_left'] as num).toInt();
      } else {
        daysLeftVal = int.tryParse(json['days_left'].toString()) ?? 0;
      }
    }

    return PeerCircleSubscriptionModel(
      circleName: json['circle_name']?.toString() ?? json['circle']?.toString() ?? 'Primary Circle',
      amount: amountStr,
      status: statusStr,
      startDate: start?.toString() ?? '',
      endDate: end?.toString() ?? '',
      daysLeft: daysLeftVal,
    );
  }
}

/// Model representing a peer who liked a post.
class PeerPostLikeModel {
  final String id;
  final String name;
  final String avatarUrl;
  final String designation;
  final String companyName;
  final String likedAt;

  const PeerPostLikeModel({
    this.id = '',
    required this.name,
    this.avatarUrl = '',
    this.designation = '',
    this.companyName = '',
    this.likedAt = '',
  });

  factory PeerPostLikeModel.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic>? userMap;
    if (json['user'] is Map) {
      userMap = Map<String, dynamic>.from(json['user']);
    } else if (json['peer'] is Map) {
      userMap = Map<String, dynamic>.from(json['peer']);
    }

    final name = json['name']?.toString() ??
        json['peer_name']?.toString() ??
        json['author_name']?.toString() ??
        userMap?['name']?.toString() ??
        userMap?['peer_name']?.toString() ??
        userMap?['display_name']?.toString() ??
        'Peer';

    final avatarUrl = json['profile_photo_url']?.toString() ??
        json['avatar_url']?.toString() ??
        json['profile_image']?.toString() ??
        json['avatar']?.toString() ??
        userMap?['profile_photo_url']?.toString() ??
        userMap?['avatar_url']?.toString() ??
        userMap?['profile_image']?.toString() ??
        '';

    final designation = json['designation']?.toString() ?? userMap?['designation']?.toString() ?? '';
    final companyName = json['company_name']?.toString() ??
        json['company']?.toString() ??
        json['business_name']?.toString() ??
        userMap?['company_name']?.toString() ??
        userMap?['company']?.toString() ??
        '';

    final likedAt = json['liked_at']?.toString() ?? json['created_at']?.toString() ?? '';

    return PeerPostLikeModel(
      id: json['id']?.toString() ?? json['like_id']?.toString() ?? '',
      name: name,
      avatarUrl: avatarUrl,
      designation: designation,
      companyName: companyName,
      likedAt: likedAt,
    );
  }
}

/// Model representing a comment on a post.
class PeerPostCommentModel {
  final String id;
  final String authorName;
  final String authorAvatarUrl;
  final String designation;
  final String companyName;
  final String content;
  final String createdAt;

  const PeerPostCommentModel({
    this.id = '',
    required this.authorName,
    this.authorAvatarUrl = '',
    this.designation = '',
    this.companyName = '',
    required this.content,
    this.createdAt = '',
  });

  factory PeerPostCommentModel.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic>? userMap;
    if (json['user'] is Map) {
      userMap = Map<String, dynamic>.from(json['user']);
    } else if (json['peer'] is Map) {
      userMap = Map<String, dynamic>.from(json['peer']);
    }

    final authorName = json['author_name']?.toString() ??
        json['name']?.toString() ??
        json['peer_name']?.toString() ??
        userMap?['name']?.toString() ??
        userMap?['peer_name']?.toString() ??
        userMap?['display_name']?.toString() ??
        'Peer';

    final authorAvatarUrl = json['author_avatar']?.toString() ??
        json['profile_photo_url']?.toString() ??
        json['avatar_url']?.toString() ??
        json['profile_image']?.toString() ??
        json['avatar']?.toString() ??
        userMap?['profile_photo_url']?.toString() ??
        userMap?['avatar_url']?.toString() ??
        userMap?['profile_image']?.toString() ??
        '';

    final designation = json['designation']?.toString() ?? userMap?['designation']?.toString() ?? '';
    final companyName = json['company_name']?.toString() ??
        json['company']?.toString() ??
        json['business_name']?.toString() ??
        userMap?['company_name']?.toString() ??
        userMap?['company']?.toString() ??
        '';

    final content = json['content']?.toString() ??
        json['comment']?.toString() ??
        json['body']?.toString() ??
        '';

    final rawDate = json['created_at']?.toString() ?? '';
    String formattedDate = rawDate;
    if (rawDate.isNotEmpty) {
      final dt = DateTimeUtils.parseUtc(rawDate);
      if (dt != null) {
        final day = dt.day.toString().padLeft(2, '0');
        final monthStr = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][dt.month - 1];
        final hourNum = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
        final hour = hourNum.toString().padLeft(2, '0');
        final min = dt.minute.toString().padLeft(2, '0');
        final ampm = dt.hour >= 12 ? 'PM' : 'AM';
        formattedDate = '$day $monthStr · $hour:$min $ampm';
      }
    }

    return PeerPostCommentModel(
      id: json['id']?.toString() ?? json['comment_id']?.toString() ?? '',
      authorName: authorName,
      authorAvatarUrl: authorAvatarUrl,
      designation: designation,
      companyName: companyName,
      content: content,
      createdAt: formattedDate,
    );
  }
}

/// Model representing a user post / creative card.
class PeerPostModel {
  final String id;
  final String authorName;
  final String authorInitials;
  final String authorAvatarUrl;
  final String designationCompany;
  final String circleName;
  final String level4Category;
  final bool isVerified;
  final String title;
  final String content;
  final String postType;
  final String? imageUrl;
  final String? dealType;
  final String? dealAmount;
  final String? targetPeerName;
  final String? targetPeerCompany;
  final String createdAt;
  final int likesCount;
  final int commentsCount;
  final bool isLiked;
  final bool canDelete;
  final bool isCreative;
  final List<PeerPostLikeModel> likes;
  final List<PeerPostCommentModel> comments;

  const PeerPostModel({
    this.id = '',
    required this.authorName,
    this.authorInitials = '',
    this.authorAvatarUrl = '',
    required this.designationCompany,
    this.circleName = '',
    this.level4Category = '',
    this.isVerified = true,
    this.title = '',
    required this.content,
    this.postType = 'standard',
    this.imageUrl,
    this.dealType,
    this.dealAmount,
    this.targetPeerName,
    this.targetPeerCompany,
    this.createdAt = '',
    this.likesCount = 0,
    this.commentsCount = 0,
    this.isLiked = false,
    this.canDelete = false,
    this.isCreative = false,
    this.likes = const [],
    this.comments = const [],
  });

  factory PeerPostModel.fromJson(Map<String, dynamic> json) {
    String id = json['id']?.toString() ?? '';
    String content = json['content']?.toString() ?? '';
    String title = json['title']?.toString() ?? '';
    String postType = json['post_type']?.toString() ?? 'standard';
    int likesCount = json['likes_count'] as int? ?? (int.tryParse(json['likes_count']?.toString() ?? '0') ?? 0);
    int commentsCount = json['comments_count'] as int? ?? (int.tryParse(json['comments_count']?.toString() ?? '0') ?? 0);

    String? imageUrl = json['image']?.toString();
    if ((imageUrl == null || imageUrl.isEmpty) && json['media'] is List) {
      final mediaList = json['media'] as List;
      for (final item in mediaList) {
        if (item is Map && (item['url'] != null || item['file_url'] != null)) {
          imageUrl = item['url']?.toString() ?? item['file_url']?.toString();
          if (imageUrl != null && imageUrl.isNotEmpty) break;
        }
      }
    }

    String rawDate = json['created_at']?.toString() ?? '';
    String formattedDate = rawDate;
    if (rawDate.isNotEmpty) {
      final dt = DateTimeUtils.parseUtc(rawDate);
      if (dt != null) {
        final day = dt.day.toString().padLeft(2, '0');
        final monthStr = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][dt.month - 1];
        final year = dt.year;
        final hourNum = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
        final hour = hourNum.toString().padLeft(2, '0');
        final min = dt.minute.toString().padLeft(2, '0');
        final ampm = dt.hour >= 12 ? 'PM' : 'AM';
        formattedDate = '$day $monthStr $year · $hour:$min $ampm';
      }
    }

    Map<String, dynamic>? userMap;
    if (json['user'] is Map) {
      userMap = Map<String, dynamic>.from(json['user']);
    } else if (json['peer'] is Map) {
      userMap = Map<String, dynamic>.from(json['peer']);
    } else if (json['author'] is Map) {
      userMap = Map<String, dynamic>.from(json['author']);
    }

    String authorName = json['author_name']?.toString() ??
        json['user_name']?.toString() ??
        json['peer_name']?.toString() ??
        json['name']?.toString() ??
        userMap?['name']?.toString() ??
        userMap?['peer_name']?.toString() ??
        userMap?['display_name']?.toString() ??
        '';

    String authorAvatarUrl = json['author_avatar']?.toString() ??
        json['avatar_url']?.toString() ??
        json['profile_photo_url']?.toString() ??
        json['profile_image']?.toString() ??
        json['avatar']?.toString() ??
        userMap?['profile_photo_url']?.toString() ??
        userMap?['avatar_url']?.toString() ??
        userMap?['profile_image']?.toString() ??
        userMap?['avatar']?.toString() ??
        '';

    String designation = json['designation']?.toString() ?? userMap?['designation']?.toString() ?? '';
    String companyName = json['company_name']?.toString() ??
        json['company']?.toString() ??
        json['business_name']?.toString() ??
        userMap?['company_name']?.toString() ??
        userMap?['company']?.toString() ??
        userMap?['business_name']?.toString() ??
        '';

    String designationCompany = designation;
    if (companyName.isNotEmpty) {
      designationCompany = designationCompany.isNotEmpty
          ? '$designationCompany · $companyName'
          : companyName;
    }

    String circleName = json['circle_name']?.toString() ?? userMap?['circle_name']?.toString() ?? '';
    String level4Category = json['level4_category']?.toString() ??
        json['category_level4']?.toString() ??
        json['level_4_category']?.toString() ??
        userMap?['level4_category']?.toString() ??
        userMap?['category_level4']?.toString() ??
        userMap?['level_4_category']?.toString() ??
        '';

    bool isLiked = json['is_liked'] as bool? ??
        (json['liked_by_me'] as bool? ?? false);

    final likesList = <PeerPostLikeModel>[];
    final rawLikes = json['likes'] ?? json['liked_peers'] ?? json['likes_list'];
    if (rawLikes is List) {
      for (final l in rawLikes) {
        if (l is Map) {
          likesList.add(PeerPostLikeModel.fromJson(Map<String, dynamic>.from(l)));
        }
      }
    }

    final commentsList = <PeerPostCommentModel>[];
    final rawComments = json['comments'] ?? json['comments_list'] ?? json['comment_peers'];
    if (rawComments is List) {
      for (final c in rawComments) {
        if (c is Map) {
          commentsList.add(PeerPostCommentModel.fromJson(Map<String, dynamic>.from(c)));
        }
      }
    }

    final bool isCreative = (json['is_creative'] == true) ||
        (json['creative_id'] != null) ||
        postType.toLowerCase().contains('creative') ||
        (json['type']?.toString().toLowerCase().contains('creative') ?? false) ||
        (json['resource_type']?.toString().toLowerCase() == 'creative');

    return PeerPostModel(
      id: id,
      authorName: authorName,
      authorAvatarUrl: authorAvatarUrl,
      designationCompany: designationCompany,
      circleName: circleName,
      level4Category: level4Category,
      title: title,
      content: content,
      postType: postType,
      imageUrl: (imageUrl != null && imageUrl.isNotEmpty) ? imageUrl : null,
      createdAt: formattedDate,
      likesCount: likesCount,
      commentsCount: commentsCount,
      isLiked: isLiked,
      isCreative: isCreative,
      likes: likesList,
      comments: commentsList,
    );
  }
}
