// lib/widgets/stories_tray.dart

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import '../models/story_model.dart';
import '../providers/feed_provider.dart';

class StoriesTray extends ConsumerWidget {
  const StoriesTray({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storiesAsync = ref.watch(storiesProvider);

    return SizedBox(
      height: 104,
      child: storiesAsync.when(
        loading: () => _ShimmerStories(),
        error: (_, __) => const SizedBox.shrink(),
        data: (stories) => _StoryList(stories: stories),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Story list
// ---------------------------------------------------------------------------
class _StoryList extends StatelessWidget {
  final List<StoryModel> stories;
  const _StoryList({required this.stories});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      itemCount: stories.length,
      itemBuilder: (context, index) => _StoryItem(story: stories[index]),
    );
  }
}

class _StoryItem extends StatelessWidget {
  final StoryModel story;
  const _StoryItem({required this.story});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () {}, // Story viewer — not in scope
      child: Container(
        width: 72,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Column(
          children: [
            _StoryRing(story: story, isDark: isDark),
            const SizedBox(height: 4),
            Text(
              story.isOwn ? 'Your Story' : story.username,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StoryRing extends StatelessWidget {
  final StoryModel story;
  final bool isDark;
  const _StoryRing({required this.story, required this.isDark});

  @override
  Widget build(BuildContext context) {
    // "Your Story" tile shows a plus button, no ring
    if (story.isOwn) {
      return Stack(
        clipBehavior: Clip.none,
        children: [
          _Avatar(url: story.avatarUrl, size: 56),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: const Color(0xFF0095F6),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark ? Colors.black : Colors.white,
                  width: 2,
                ),
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 12),
            ),
          ),
        ],
      );
    }

    // Unviewed → gradient ring; Viewed → grey ring
    return Container(
      width: 62,
      height: 62,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: story.isViewed
            ? null
            : const LinearGradient(
                colors: [
                  Color(0xFFF58529),
                  Color(0xFFDD2A7B),
                  Color(0xFF8134AF),
                  Color(0xFF515BD4),
                ],
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
              ),
        color: story.isViewed ? const Color(0xFFDBDBDB) : null,
      ),
      padding: const EdgeInsets.all(2.5),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDark ? Colors.black : Colors.white,
        ),
        padding: const EdgeInsets.all(2),
        child: _Avatar(url: story.avatarUrl, size: 50),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String url;
  final double size;
  const _Avatar({required this.url, required this.size});

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (_, __) => Container(
          width: size,
          height: size,
          color: Colors.grey[300],
        ),
        errorWidget: (_, __, ___) => Container(
          width: size,
          height: size,
          color: Colors.grey[300],
          child: const Icon(Icons.person, color: Colors.grey),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shimmer placeholder
// ---------------------------------------------------------------------------
class _ShimmerStories extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE0E0E0),
      highlightColor: isDark ? const Color(0xFF3A3A3A) : const Color(0xFFF5F5F5),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: 8,
        itemBuilder: (_, __) => Container(
          width: 72,
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Column(
            children: [
              Container(
                width: 62,
                height: 62,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                height: 10,
                width: 50,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
