class UserEntity {
  final String uid;
  final String name;
  final String email;
  final String photoUrl;
  final String phoneNumber;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;

  const UserEntity({
    required this.uid,
    required this.name,
    required this.email,
    this.photoUrl = '',
    this.phoneNumber = '',
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
  });
}
