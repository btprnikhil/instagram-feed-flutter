// lib/providers/feed_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/post_model.dart';
import '../models/story_model.dart';
import '../services/post_repository.dart';

// ---------------------------------------------------------------------------
// Repository provider (singleton)
// ---------------------------------------------------------------------------
final postRepositoryProvider = Provider<PostRepository>((_) => PostRepository());

// ---------------------------------------------------------------------------
// Stories provider
// ---------------------------------------------------------------------------
final storiesProvider = FutureProvider<List<StoryModel>>((ref) {
  return ref.read(postRepositoryProvider).fetchStories();
});

// ---------------------------------------------------------------------------
// Feed state
// ---------------------------------------------------------------------------
class FeedState {
  final List<PostModel> posts;
  final bool isLoadingInitial;
  final bool isLoadingMore;
  final bool hasError;
  final int currentPage;
  final bool hasReachedMax;

  const FeedState({
    this.posts = const [],
    this.isLoadingInitial = true,
    this.isLoadingMore = false,
    this.hasError = false,
    this.currentPage = 0,
    this.hasReachedMax = false,
  });

  FeedState copyWith({
    List<PostModel>? posts,
    bool? isLoadingInitial,
    bool? isLoadingMore,
    bool? hasError,
    int? currentPage,
    bool? hasReachedMax,
  }) {
    return FeedState(
      posts: posts ?? this.posts,
      isLoadingInitial: isLoadingInitial ?? this.isLoadingInitial,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasError: hasError ?? this.hasError,
      currentPage: currentPage ?? this.currentPage,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }
}

// ---------------------------------------------------------------------------
// Feed notifier
// ---------------------------------------------------------------------------
class FeedNotifier extends StateNotifier<FeedState> {
  final PostRepository _repository;

  FeedNotifier(this._repository) : super(const FeedState()) {
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    try {
      final posts = await _repository.fetchPosts(page: 0);
      state = state.copyWith(
        posts: posts,
        isLoadingInitial: false,
        currentPage: 1,
      );
    } catch (_) {
      state = state.copyWith(isLoadingInitial: false, hasError: true);
    }
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || state.hasReachedMax) return;

    state = state.copyWith(isLoadingMore: true);
    try {
      final newPosts = await _repository.fetchPosts(page: state.currentPage);
      // Stop after 5 pages (50 posts) to simulate a real feed end
      final reachedMax = state.currentPage >= 4;
      state = state.copyWith(
        posts: [...state.posts, ...newPosts],
        isLoadingMore: false,
        currentPage: state.currentPage + 1,
        hasReachedMax: reachedMax,
      );
    } catch (_) {
      state = state.copyWith(isLoadingMore: false, hasError: true);
    }
  }

  void toggleLike(String postId) {
    state = state.copyWith(
      posts: state.posts.map((post) {
        if (post.id == postId) {
          return post.copyWith(
            isLiked: !post.isLiked,
            likeCount: post.isLiked ? post.likeCount - 1 : post.likeCount + 1,
          );
        }
        return post;
      }).toList(),
    );
  }

  void toggleSave(String postId) {
    state = state.copyWith(
      posts: state.posts.map((post) {
        if (post.id == postId) {
          return post.copyWith(isSaved: !post.isSaved);
        }
        return post;
      }).toList(),
    );
  }

  Future<void> refresh() async {
    state = const FeedState();
    await _loadInitial();
  }
}

final feedProvider = StateNotifierProvider<FeedNotifier, FeedState>((ref) {
  return FeedNotifier(ref.read(postRepositoryProvider));
});
