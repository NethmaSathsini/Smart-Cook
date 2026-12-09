class UserProfileModel {
  final String uid;
  final String fullName;
  final String email;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const UserProfileModel({
    required this.uid,
    required this.fullName,
    required this.email,
    this.createdAt,
    this.updatedAt,
  });

  factory UserProfileModel.fromMap({
    required String uid,
    required Map<String, dynamic> map,
  }) {
    return UserProfileModel(
      uid: uid,
      fullName: map['fullName'] as String,
      email: map['email'] as String,
      createdAt: map['createdAt'] as DateTime?,
      updatedAt: map['updatedAt'] as DateTime?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'email': email,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}
