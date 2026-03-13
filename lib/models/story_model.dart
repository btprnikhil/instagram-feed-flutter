// lib/models/story_model.dart

import 'package:equatable/equatable.dart';

class StoryModel extends Equatable {
  final String id;
  final String username;
  final String avatarUrl;
  final bool isViewed;
  final bool isOwn; // "Your Story" tile

  const StoryModel({
    required this.id,
    required this.username,
    required this.avatarUrl,
    this.isViewed = false,
    this.isOwn = false,
  });

  @override
  List<Object?> get props => [id, username, avatarUrl, isViewed, isOwn];
}
