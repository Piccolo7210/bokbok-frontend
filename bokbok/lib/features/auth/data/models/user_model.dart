class UserModel {
  final String id;
  final String name;
  final String phone;
  final String? email;
  final String? avatarUrl;
  final String? about;
  final String status;
  final DateTime? lastSeen;

  const UserModel({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    this.avatarUrl,
    this.about,
    required this.status,
    this.lastSeen,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id:        json['id'] as String,
      name:      json['name'] as String,
      phone:     json['phone'] as String? ?? '',
      email:     json['email'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      about:     json['about'] as String?,
      status:    json['status'] as String? ?? 'OFFLINE',
      lastSeen:  json['lastSeen'] != null
          ? DateTime.tryParse(json['lastSeen'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id':        id,
        'name':      name,
        'phone':     phone,
        'email':     email,
        'avatarUrl': avatarUrl,
        'about':     about,
        'status':    status,
        'lastSeen':  lastSeen?.toIso8601String(),
      };

  UserModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    String? avatarUrl,
    String? about,
    String? status,
    DateTime? lastSeen,
  }) {
    return UserModel(
      id:        id        ?? this.id,
      name:      name      ?? this.name,
      phone:     phone     ?? this.phone,
      email:     email     ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      about:     about     ?? this.about,
      status:    status    ?? this.status,
      lastSeen:  lastSeen  ?? this.lastSeen,
    );
  }
}