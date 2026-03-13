// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/feed_provider.dart';
import '../widgets/instagram_app_bar.dart';
import '../widgets/post_card.dart';
import '../widgets/shimmer_post_card.dart';
import '../widgets/stories_tray.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  /// Triggers pagination when the user is 2 posts (~1200px) from the bottom.
  void _onScroll() {
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 1200) {
      ref.read(feedProvider.notifier).loadMore();
    }
  }

  void _showUnimplementedSnackbar(String feature) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature coming soon!'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final feedState = ref.watch(feedProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.black : Colors.white,
      appBar: InstagramAppBar(
        onNotificationTap: () => _showUnimplementedSnackbar('Notifications'),
        onMessageTap: () => _showUnimplementedSnackbar('Direct Messages'),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(feedProvider.notifier).refresh(),
        color: const Color(0xFF0095F6),
        child: feedState.isLoadingInitial
            ? _buildShimmerFeed()
            : feedState.hasError && feedState.posts.isEmpty
                ? _buildErrorState()
                : _buildFeed(feedState, isDark),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Shimmer feed (initial load)
  // ---------------------------------------------------------------------------
  Widget _buildShimmerFeed() {
    return CustomScrollView(
      slivers: [
        // Shimmer stories tray
        const SliverToBoxAdapter(child: StoriesTray()),
        const SliverToBoxAdapter(child: Divider(height: 0.5, thickness: 0.5)),

        // Shimmer post cards
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (_, __) => const ShimmerPostCard(),
            childCount: 4,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Real feed
  // ---------------------------------------------------------------------------
  Widget _buildFeed(feedState, bool isDark) {
    // Total items = posts + stories tray + divider + (optional load-more indicator)
    return CustomScrollView(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        // Stories tray
        const SliverToBoxAdapter(child: StoriesTray()),
        SliverToBoxAdapter(
          child: Divider(
            height: 0.5,
            thickness: 0.5,
            color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFDBDBDB),
          ),
        ),

        // Post list
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              // Post separator
              if (index.isOdd) {
                return Divider(
                  height: 0.5,
                  thickness: 0.5,
                  color:
                      isDark ? const Color(0xFF2A2A2A) : const Color(0xFFDBDBDB),
                );
              }
              final postIndex = index ~/ 2;
              if (postIndex >= feedState.posts.length) return null;
              return PostCard(
                key: ValueKey(feedState.posts[postIndex].id),
                post: feedState.posts[postIndex],
              );
            },
            childCount: feedState.posts.length * 2,
          ),
        ),

        // Load-more indicator at bottom
        SliverToBoxAdapter(
          child: feedState.isLoadingMore
              ? const _LoadMoreIndicator()
              : feedState.hasReachedMax
                  ? const _EndOfFeedMessage()
                  : const SizedBox(height: 20),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Error state
  // ---------------------------------------------------------------------------
  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.wifi_off, size: 48, color: Color(0xFF8E8E8E)),
          const SizedBox(height: 12),
          const Text('Unable to load feed',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          const Text('Check your connection and try again.',
              style: TextStyle(fontSize: 13, color: Color(0xFF8E8E8E))),
          const SizedBox(height: 20),
          TextButton(
            onPressed: () => ref.read(feedProvider.notifier).refresh(),
            child: const Text('Retry', style: TextStyle(color: Color(0xFF0095F6))),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Load more indicator (shimmer-tinted row at bottom)
// ---------------------------------------------------------------------------
class _LoadMoreIndicator extends StatelessWidget {
  const _LoadMoreIndicator();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 20),
      child: Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation(Color(0xFF0095F6)),
          ),
        ),
      ),
    );
  }
}

class _EndOfFeedMessage extends StatelessWidget {
  const _EndOfFeedMessage();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(24),
      child: Center(
        child: Text(
          "You're all caught up! 🎉",
          style: TextStyle(color: Color(0xFF8E8E8E), fontSize: 13),
        ),
      ),
    );
  }
}
