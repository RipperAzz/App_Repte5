import '../../../dashboard/domain/enums/health_enums.dart';

/// Emergency or family caregiver contact authorized to receive alerts.
class CaregiverContactModel {
  const CaregiverContactModel({
    required this.id,
    required this.name,
    required this.relation,
    required this.phoneOrEmail,
    required this.receiveAmberAlerts,
    required this.receiveRedAlerts,
  });

  final String id;
  final String name;
  final String relation;
  final String phoneOrEmail;
  final bool receiveAmberAlerts;
  final bool receiveRedAlerts;

  factory CaregiverContactModel.fromJson(Map<String, dynamic> json) {
    final name = (json['name'] ?? '').toString();
    final phoneOrEmail =
        (json['phoneOrEmail'] ?? json['phone_or_email'] ?? '').toString();
    return CaregiverContactModel(
      id: (json['id'] ?? '$name-$phoneOrEmail').toString(),
      name: name,
      relation: (json['relation'] ?? '').toString(),
      phoneOrEmail: phoneOrEmail,
      receiveAmberAlerts:
          (json['receiveAmberAlerts'] ?? json['receive_amber_alerts']) == true,
      receiveRedAlerts:
          (json['receiveRedAlerts'] ?? json['receive_red_alerts']) == true,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'relation': relation,
    'phoneOrEmail': phoneOrEmail,
    'receiveAmberAlerts': receiveAmberAlerts,
    'receiveRedAlerts': receiveRedAlerts,
  };

  CaregiverContactModel copyWith({
    String? id,
    String? name,
    String? relation,
    String? phoneOrEmail,
    bool? receiveAmberAlerts,
    bool? receiveRedAlerts,
  }) {
    return CaregiverContactModel(
      id: id ?? this.id,
      name: name ?? this.name,
      relation: relation ?? this.relation,
      phoneOrEmail: phoneOrEmail ?? this.phoneOrEmail,
      receiveAmberAlerts: receiveAmberAlerts ?? this.receiveAmberAlerts,
      receiveRedAlerts: receiveRedAlerts ?? this.receiveRedAlerts,
    );
  }
}

/// User profile, adaptive monitoring mode, explicit consent, and caregivers.
class UserProfileModel {
  const UserProfileModel({
    required this.id,
    required this.displayName,
    required this.profileType,
    required this.sharingEnabled,
    required this.caregivers,
  });

  final String id;
  final String displayName;
  final UserProfileType profileType;
  final bool sharingEnabled;
  final List<CaregiverContactModel> caregivers;

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    final rawCaregivers = (json['caregivers'] as List?) ?? const [];
    return UserProfileModel(
      id: (json['id'] ?? '').toString(),
      displayName: (json['displayName'] ?? json['display_name'] ?? '').toString(),
      profileType: UserProfileType.fromJson(
        (json['profileType'] ?? json['profile_type'])?.toString(),
      ),
      sharingEnabled:
          (json['sharingEnabled'] ?? json['sharing_enabled']) == true,
      caregivers: rawCaregivers
          .whereType<Map>()
          .map(
            (e) => CaregiverContactModel.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'displayName': displayName,
    'profileType': profileType.toJson(),
    'sharingEnabled': sharingEnabled,
    'caregivers': caregivers.map((c) => c.toJson()).toList(),
  };

  UserProfileModel copyWith({
    String? id,
    String? displayName,
    UserProfileType? profileType,
    bool? sharingEnabled,
    List<CaregiverContactModel>? caregivers,
  }) {
    return UserProfileModel(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      profileType: profileType ?? this.profileType,
      sharingEnabled: sharingEnabled ?? this.sharingEnabled,
      caregivers: caregivers ?? this.caregivers,
    );
  }
}
