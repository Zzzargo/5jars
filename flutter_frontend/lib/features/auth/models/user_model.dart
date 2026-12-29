class UserModel {
  final String id;
  final String username;
  final String nickname;
  final DateTime? createdAt;

  UserModel({
    required this.id,
    required this.username,
    required this.nickname,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      username: json['username'] as String,
      nickname: json['nickname'] as String,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
    );
  }
}
