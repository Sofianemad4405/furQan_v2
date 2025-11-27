import 'package:json_annotation/json_annotation.dart';

part 'user_metadata.g.dart';

@JsonSerializable()
class UserMetadata {
  @JsonKey(name: 'user_id')
  final String userId;

  @JsonKey(name: 'user_name')
  final String userName;

  @JsonKey(name: 'email')
  final String email;

  @JsonKey(name: 'bio')
  final String? bio;

  @JsonKey(name: 'profile_image')
  final String? profileImage;

  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  UserMetadata({
    required this.userId,
    required this.userName,
    required this.email,
    this.bio,
    this.profileImage,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory UserMetadata.fromJson(Map<String, dynamic> json) =>
      _$UserMetadataFromJson(json);

  Map<String, dynamic> toJson() => _$UserMetadataToJson(this);

  UserMetadata copyWith({
    String? userId,
    String? userName,
    String? email,
    String? bio,
    String? profileImage,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserMetadata(
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      email: email ?? this.email,
      bio: bio ?? this.bio,
      profileImage: profileImage ?? this.profileImage,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}
