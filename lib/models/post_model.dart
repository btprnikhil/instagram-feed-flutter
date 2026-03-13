// lib/models/post_model.dart

import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final String id;
  final String username;
  final String avatarUrl;
  final bool isVerified;

  const UserModel({
    required this.id,
    required this.username,
    required this.avatarUrl,
    this.isVerified = false,
  });

  @override
  List<Object?> get props => [id, username, avatarUrl, isVerified];
}

class PostModel extends Equatable {
  final String id;
  final UserModel user;
  final List<String> imageUrls; // supports carousel
  final String caption;
  final int likeCount;
  final int commentCount;
  final String timeAgo;
  final bool isLiked;
  final bool isSaved;
  final String? location;

  const PostModel({
    required this.id,
    required this.user,
    required this.imageUrls,
    required this.caption,
    required this.likeCount,
    required this.commentCount,
    required this.timeAgo,
    this.isLiked = false,
    this.isSaved = false,
    this.location,
  });

  PostModel copyWith({
    String? id,
    UserModel? user,
    List<String>? imageUrls,
    String? caption,
    int? likeCount,
    int? commentCount,
    String? timeAgo,
    bool? isLiked,
    bool? isSaved,
    String? location,
  }) {
    return PostModel(
      id: id ?? this.id,
      user: user ?? this.user,
      imageUrls: imageUrls ?? this.imageUrls,
      caption: caption ?? this.caption,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
      timeAgo: timeAgo ?? this.timeAgo,
      isLiked: isLiked ?? this.isLiked,
      isSaved: isSaved ?? this.isSaved,
      location: location ?? this.location,
    );
  }

  @override
  List<Object?> get props => [
        id,
        user,
        imageUrls,
        caption,
        likeCount,
        commentCount,
        timeAgo,
        isLiked,
        isSaved,
        location,
      ];
}
