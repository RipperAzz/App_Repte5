/// User summary returned by FastAPI `/api/v1/users/*` endpoints.
class BackendUserModel {
  const BackendUserModel({
    required this.id,
    required this.email,
    required this.name,
    this.dni,
    required this.birthDate,
    required this.age,
    required this.diseases,
    required this.sports,
    this.children = const [],
    this.parents = const [],
  });

  final int id;
  final String email;
  final String name;
  final String? dni;
  final DateTime birthDate;
  final int age;
  final List<String> diseases;
  final List<String> sports;
  final List<BackendUserModel> children;
  final List<BackendUserModel> parents;

  factory BackendUserModel.fromJson(Map<String, dynamic> json) {
    final birthRaw = (json['birth_date'] ?? json['birthDate'] ?? '1995-01-01')
        .toString();
    final rawChildren = (json['children'] as List?) ?? const [];
    final rawParents = (json['parents'] as List?) ?? const [];

    return BackendUserModel(
      id: ((json['id'] ?? 1) as num).toInt(),
      email: (json['email'] ?? '').toString(),
      name: (json['name'] ?? 'Usuari').toString(),
      dni: json['dni']?.toString(),
      birthDate: DateTime.tryParse(birthRaw) ?? DateTime(1995, 1, 1),
      age: ((json['age'] ?? 30) as num).toInt(),
      diseases: ((json['diseases'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      sports: ((json['sports'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      children: rawChildren
          .whereType<Map>()
          .map((e) => BackendUserModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      parents: rawParents
          .whereType<Map>()
          .map((e) => BackendUserModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'name': name,
    'dni': dni,
    'birth_date': _formatIsoDate(birthDate),
    'age': age,
    'diseases': diseases,
    'sports': sports,
    'children': children.map((c) => c.toJson()).toList(),
    'parents': parents.map((p) => p.toJson()).toList(),
  };

  BackendUserModel copyWith({
    int? id,
    String? email,
    String? name,
    String? dni,
    bool clearDni = false,
    DateTime? birthDate,
    int? age,
    List<String>? diseases,
    List<String>? sports,
    List<BackendUserModel>? children,
    List<BackendUserModel>? parents,
  }) {
    return BackendUserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      dni: clearDni ? null : (dni ?? this.dni),
      birthDate: birthDate ?? this.birthDate,
      age: age ?? this.age,
      diseases: diseases ?? this.diseases,
      sports: sports ?? this.sports,
      children: children ?? this.children,
      parents: parents ?? this.parents,
    );
  }

  static String _formatIsoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}

/// Authenticated user session stored in Riverpod and [LocalCache].
class AuthSessionModel {
  const AuthSessionModel({
    required this.accessToken,
    required this.user,
  });

  final String accessToken;
  final BackendUserModel user;

  factory AuthSessionModel.fromJson(Map<String, dynamic> json) {
    return AuthSessionModel(
      accessToken: (json['access_token'] ?? json['accessToken'] ?? '').toString(),
      user: BackendUserModel.fromJson(
        Map<String, dynamic>.from((json['user'] as Map?) ?? const {}),
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    'access_token': accessToken,
    'user': user.toJson(),
  };

  AuthSessionModel copyWith({
    String? accessToken,
    BackendUserModel? user,
  }) {
    return AuthSessionModel(
      accessToken: accessToken ?? this.accessToken,
      user: user ?? this.user,
    );
  }
}
