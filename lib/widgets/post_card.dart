// lib/widgets/post_card.dart

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../models/post_model.dart';
import '../providers/feed_provider.dart';
import 'pinch_to_zoom.dart';

class PostCard extends ConsumerStatefulWidget {
  final PostModel post;

  const PostCard({super.key, required this.post});

  @override
  ConsumerState<PostCard> createState() => _PostCardState();
}

class _PostCardState extends ConsumerState<PostCard>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Double-tap like animation
  late AnimationController _heartController;
  late Animation<double> _heartScale;
  late Animation<double> _heartOpacity;
  bool _showHeart = false;

  @override
  void initState() {
    super.initState();
    _heartController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _heartScale = TweenSequence([
      TweenSequenceItem(
          tween: Tween(begin: 0.0, end: 1.2)
              .chain(CurveTween(curve: Curves.easeOut)),
          weight: 40),
      TweenSequenceItem(
          tween: Tween(begin: 1.2, end: 1.0)
              .chain(CurveTween(curve: Curves.easeIn)),
          weight: 20),
      TweenSequenceItem(
          tween: Tween(begin: 1.0, end: 1.0), weight: 20),
      TweenSequenceItem(
          tween: Tween(begin: 1.0, end: 0.0)
              .chain(CurveTween(curve: Curves.easeIn)),
          weight: 20),
    ]).animate(_heartController);
    _heartOpacity = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 60),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 20),
    ]).animate(_heartController);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _heartController.dispose();
    super.dispose();
  }

  void _handleDoubleTap() {
    if (!widget.post.isLiked) {
      ref.read(feedProvider.notifier).toggleLike(widget.post.id);
    }
    setState(() => _showHeart = true);
    _heartController.forward(from: 0).then((_) {
      if (mounted) setState(() => _showHeart = false);
    });
  }

  void _showSnackbar(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Header ──────────────────────────────────────────────────────────
        _PostHeader(post: post, isDark: isDark),

        // ── Media ───────────────────────────────────────────────────────────
        _PostMedia(
          post: post,
          pageController: _pageController,
          currentPage: _currentPage,
          showHeart: _showHeart,
          heartScale: _heartScale,
          heartOpacity: _heartOpacity,
          onDoubleTap: _handleDoubleTap,
          onPageChanged: (page) => setState(() => _currentPage = page),
        ),

        // ── Actions ─────────────────────────────────────────────────────────
        _PostActions(
          post: post,
          currentPage: _currentPage,
          pageController: _pageController,
          isDark: isDark,
          onCommentTap: () => _showSnackbar('Comments coming soon!'),
          onShareTap: () => _showSnackbar('Share feature coming soon!'),
        ),

        // ── Like count ──────────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            '${_formatCount(post.likeCount)} likes',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13.5,
              color: textColor,
            ),
          ),
        ),

        // ── Caption ─────────────────────────────────────────────────────────
        _Caption(post: post, textColor: textColor),

        // ── Comment count ───────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.only(left: 12, top: 2),
          child: GestureDetector(
            onTap: () => _showSnackbar('Comments coming soon!'),
            child: Text(
              'View all ${_formatCount(post.commentCount)} comments',
              style: TextStyle(
                color: isDark ? const Color(0xFF8E8E8E) : const Color(0xFF8E8E8E),
                fontSize: 13,
              ),
            ),
          ),
        ),

        // ── Timestamp ───────────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.only(left: 12, top: 4, bottom: 10),
          child: Text(
            _timeAgoText(post.timeAgo),
            style: const TextStyle(
              color: Color(0xFF8E8E8E),
              fontSize: 10,
              letterSpacing: 0.2,
            ),
          ),
        ),
      ],
    );
  }

  String _formatCount(int count) {
    if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(1)}M';
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}K';
    return count.toString();
  }

  String _timeAgoText(String ago) {
    if (ago.endsWith('m')) return '${ago.replaceAll('m', '')} MINUTES AGO';
    if (ago.endsWith('h')) return '${ago.replaceAll('h', '')} HOURS AGO';
    if (ago.endsWith('d')) return '${ago.replaceAll('d', '')} DAYS AGO';
    return ago.toUpperCase();
  }
}

// ---------------------------------------------------------------------------
// Post Header
// ---------------------------------------------------------------------------
class _PostHeader extends StatelessWidget {
  final PostModel post;
  final bool isDark;
  const _PostHeader({required this.post, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          // Avatar with story ring
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  Color(0xFFF58529),
                  Color(0xFFDD2A7B),
                  Color(0xFF8134AF),
                ],
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
              ),
            ),
            padding: const EdgeInsets.all(2),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark ? Colors.black : Colors.white,
              ),
              padding: const EdgeInsets.all(1.5),
              child: ClipOval(
                child: CachedNetworkImage(
                  imageUrl: post.user.avatarUrl,
                  width: 28,
                  height: 28,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Container(
                    color: Colors.grey[300],
                    child: const Icon(Icons.person, size: 16),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Username + location
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      post.user.username,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    if (post.user.isVerified) ...[
                      const SizedBox(width: 4),
                      const Icon(Icons.verified,
                          color: Color(0xFF0095F6), size: 14),
                    ],
                  ],
                ),
                if (post.location != null)
                  Text(
                    post.location!,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF8E8E8E),
                    ),
                  ),
              ],
            ),
          ),
          // Three-dot menu
          IconButton(
            onPressed: () {},
            icon: Icon(
              Icons.more_horiz,
              color: isDark ? Colors.white : Colors.black,
              size: 24,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Post Media (image / carousel)
// ---------------------------------------------------------------------------
class _PostMedia extends StatelessWidget {
  final PostModel post;
  final PageController pageController;
  final int currentPage;
  final bool showHeart;
  final Animation<double> heartScale;
  final Animation<double> heartOpacity;
  final VoidCallback onDoubleTap;
  final ValueChanged<int> onPageChanged;

  const _PostMedia({
    required this.post,
    required this.pageController,
    required this.currentPage,
    required this.showHeart,
    required this.heartScale,
    required this.heartOpacity,
    required this.onDoubleTap,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isCarousel = post.imageUrls.length > 1;

    return Stack(
      children: [
        GestureDetector(
          onDoubleTap: onDoubleTap,
          child: AspectRatio(
            aspectRatio: 1,
            child: isCarousel
                ? PageView.builder(
                    controller: pageController,
                    itemCount: post.imageUrls.length,
                    onPageChanged: onPageChanged,
                    itemBuilder: (_, i) =>
                        _ZoomableImage(url: post.imageUrls[i]),
                  )
                : _ZoomableImage(url: post.imageUrls.first),
          ),
        ),

        // Carousel dot indicator
        if (isCarousel)
          Positioned(
            bottom: 10,
            left: 0,
            right: 0,
            child: Center(
              child: AnimatedSmoothIndicator(
                activeIndex: currentPage,
                count: post.imageUrls.length,
                effect: const WormEffect(
                  dotWidth: 6,
                  dotHeight: 6,
                  activeDotColor: Color(0xFF0095F6),
                  dotColor: Color(0xFFB3B3B3),
                  spacing: 5,
                ),
              ),
            ),
          ),

        // Carousel page counter badge (top-right)
        if (isCarousel)
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${currentPage + 1}/${post.imageUrls.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

        // Double-tap heart animation
        if (showHeart)
          Positioned.fill(
            child: Center(
              child: AnimatedBuilder(
                animation: heartScale,
                builder: (_, __) => Opacity(
                  opacity: heartOpacity.value,
                  child: Transform.scale(
                    scale: heartScale.value,
                    child: const Icon(
                      Icons.favorite,
                      color: Colors.white,
                      size: 80,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Individual zoomable image
// ---------------------------------------------------------------------------
class _ZoomableImage extends StatelessWidget {
  final String url;
  const _ZoomableImage({required this.url});

  @override
  Widget build(BuildContext context) {
    return PinchToZoom(
      child: CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        placeholder: (_, __) => Container(color: Colors.grey[200]),
        errorWidget: (_, __, ___) => Container(
          color: Colors.grey[200],
          child: const Center(
            child: Icon(Icons.broken_image, color: Colors.grey, size: 40),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Post Actions (like, comment, share, save)
// ---------------------------------------------------------------------------
class _PostActions extends ConsumerWidget {
  final PostModel post;
  final int currentPage;
  final PageController pageController;
  final bool isDark;
  final VoidCallback onCommentTap;
  final VoidCallback onShareTap;

  const _PostActions({
    required this.post,
    required this.currentPage,
    required this.pageController,
    required this.isDark,
    required this.onCommentTap,
    required this.onShareTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iconColor = isDark ? Colors.white : Colors.black;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: Row(
        children: [
          // Like button
          _AnimatedLikeButton(post: post, iconColor: iconColor),

          // Comment button
          IconButton(
            onPressed: onCommentTap,
            icon: Icon(Icons.chat_bubble_outline, color: iconColor, size: 24),
            padding: const EdgeInsets.all(6),
            constraints: const BoxConstraints(),
          ),

          // Share button
          IconButton(
            onPressed: onShareTap,
            icon: Icon(Icons.send_outlined, color: iconColor, size: 24),
            padding: const EdgeInsets.all(6),
            constraints: const BoxConstraints(),
          ),

          const Spacer(),

          // Save button
          _SaveButton(post: post, iconColor: iconColor),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Animated Like Button
// ---------------------------------------------------------------------------
class _AnimatedLikeButton extends ConsumerStatefulWidget {
  final PostModel post;
  final Color iconColor;

  const _AnimatedLikeButton({required this.post, required this.iconColor});

  @override
  ConsumerState<_AnimatedLikeButton> createState() =>
      _AnimatedLikeButtonState();
}

class _AnimatedLikeButtonState extends ConsumerState<_AnimatedLikeButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scale = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.3), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTap() {
    _controller.forward(from: 0);
    ref.read(feedProvider.notifier).toggleLike(widget.post.id);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _onTap,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: AnimatedBuilder(
          animation: _scale,
          builder: (_, child) => Transform.scale(
            scale: _scale.value,
            child: child,
          ),
          child: Icon(
            widget.post.isLiked ? Icons.favorite : Icons.favorite_border,
            color: widget.post.isLiked ? const Color(0xFFFF3040) : widget.iconColor,
            size: 26,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Save Button
// ---------------------------------------------------------------------------
class _SaveButton extends ConsumerWidget {
  final PostModel post;
  final Color iconColor;

  const _SaveButton({required this.post, required this.iconColor});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () => ref.read(feedProvider.notifier).toggleSave(post.id),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(
          post.isSaved ? Icons.bookmark : Icons.bookmark_border,
          color: post.isSaved ? Colors.black : iconColor,
          size: 26,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Caption
// ---------------------------------------------------------------------------
class _Caption extends StatefulWidget {
  final PostModel post;
  final Color textColor;
  const _Caption({required this.post, required this.textColor});

  @override
  State<_Caption> createState() => _CaptionState();
}

class _CaptionState extends State<_Caption> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 12, right: 12, top: 4),
      child: RichText(
        text: TextSpan(
          style: TextStyle(fontSize: 13.5, color: widget.textColor),
          children: [
            TextSpan(
              text: widget.post.user.username + ' ',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            TextSpan(
              text: _expanded
                  ? widget.post.caption
                  : _truncate(widget.post.caption),
            ),
            if (!_expanded && widget.post.caption.length > 80)
              WidgetSpan(
                child: GestureDetector(
                  onTap: () => setState(() => _expanded = true),
                  child: const Text(
                    ' more',
                    style: TextStyle(color: Color(0xFF8E8E8E), fontSize: 13.5),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _truncate(String text) {
    if (text.length <= 80) return text;
    return text.substring(0, 80) + '...';
  }
}
