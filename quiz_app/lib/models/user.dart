class User {
  final String userId;
  final String email;
  final String username;
  final String? profilePicture;
  final bool isPremium;
  final String authProvider;
  final DateTime? premiumExpiresAt;
  final DateTime? lastLogin;
  final DateTime createdAt;

  User({
    required this.userId,
    required this.email,
    required this.username,
    this.profilePicture,
    required this.isPremium,
    required this.authProvider,
    this.premiumExpiresAt,
    this.lastLogin,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      userId: json['user_id'] ?? '',
      email: json['email'] ?? '',
      username: json['username'] ?? '',
      profilePicture: json['profile_picture'],
      isPremium: json['is_premium'] ?? false,
      authProvider: json['auth_provider'] ?? 'email',
      premiumExpiresAt: json['premium_expires_at'] != null
          ? DateTime.parse(json['premium_expires_at'])
          : null,
      lastLogin: json['last_login'] != null
          ? DateTime.parse(json['last_login'])
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'email': email,
      'username': username,
      'profile_picture': profilePicture,
      'is_premium': isPremium,
      'auth_provider': authProvider,
      'premium_expires_at': premiumExpiresAt?.toIso8601String(),
      'last_login': lastLogin?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }
}
