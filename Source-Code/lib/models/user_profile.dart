class UserProfile {
  final String id;
  final String name;
  final String email;
  final String passwordHash;
  final String role;
  final bool isSafetyOfficer;
  final String? avatarPath;
  final int avatarColorValue;

  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    this.role = 'Building Safety Manager',
    this.isSafetyOfficer = true,
    this.avatarPath,
    this.avatarColorValue = 0xFF1565C0,
  });

  UserProfile copyWith({
    String? id,
    String? name,
    String? email,
    String? passwordHash,
    String? role,
    bool? isSafetyOfficer,
    String? avatarPath,
    bool clearAvatar = false,
    int? avatarColorValue,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      role: role ?? this.role,
      isSafetyOfficer: isSafetyOfficer ?? this.isSafetyOfficer,
      avatarPath: clearAvatar ? null : (avatarPath ?? this.avatarPath),
      avatarColorValue: avatarColorValue ?? this.avatarColorValue,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'passwordHash': passwordHash,
        'role': role,
        'isSafetyOfficer': isSafetyOfficer,
        'avatarPath': avatarPath,
        'avatarColorValue': avatarColorValue,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        id: json['id'] as String? ?? 'user_default',
        name: json['name'] as String? ?? 'Safety Manager',
        email: json['email'] as String? ?? '',
        passwordHash: json['passwordHash'] as String? ?? '',
        role: json['role'] as String? ?? 'Building Safety Manager',
        isSafetyOfficer: json['isSafetyOfficer'] as bool? ?? true,
        avatarPath: json['avatarPath'] as String?,
        avatarColorValue: json['avatarColorValue'] as int? ?? 0xFF1565C0,
      );
}
