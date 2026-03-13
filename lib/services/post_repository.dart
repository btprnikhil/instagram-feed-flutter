// lib/services/post_repository.dart

import 'dart:async';
import '../models/post_model.dart';
import '../models/story_model.dart';

/// PostRepository is the single source of truth for feed data.
/// It simulates a real API with a 1.5-second latency on first load
/// and 1-second latency on subsequent page fetches.
class PostRepository {
  static const int _pageSize = 10;

  // ---------------------------------------------------------------------------
  // Mock asset URLs (public, no bundling required)
  // High-quality Unsplash images used; repeated as the brief permits.
  // ---------------------------------------------------------------------------
  static const List<String> _imagePool = [
    'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800&q=80', // mountain
    'https://images.unsplash.com/photo-1469474968028-56623f02e42e?w=800&q=80', // nature
    'https://images.unsplash.com/photo-1501854140801-50d01698950b?w=800&q=80', // landscape
    'https://images.unsplash.com/photo-1472214103451-9374bd1c798e?w=800&q=80', // forest
    'https://images.unsplash.com/photo-1433086966358-54859d0ed716?w=800&q=80', // waterfall
    'https://images.unsplash.com/photo-1447752875215-b2761acb3c5d?w=800&q=80', // misty forest
    'https://images.unsplash.com/photo-1491553895911-0055eca6402d?w=800&q=80', // sneakers
    'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=800&q=80', // food
    'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=800&q=80', // healthy food
    'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=800&q=80', // coffee
    'https://images.unsplash.com/photo-1518791841217-8f162f1912da?w=800&q=80', // cat
    'https://images.unsplash.com/photo-1543466835-00a7907e9de1?w=800&q=80', // dog
    'https://images.unsplash.com/photo-1519125323398-675f0ddb6308?w=800&q=80', // architecture
    'https://images.unsplash.com/photo-1555993539-1732b0258235?w=800&q=80', // city night
    'https://images.unsplash.com/photo-1500534314209-a25ddb2bd429?w=800&q=80', // travel
  ];

  static const List<String> _avatarPool = [
    'https://i.pravatar.cc/150?img=1',
    'https://i.pravatar.cc/150?img=2',
    'https://i.pravatar.cc/150?img=3',
    'https://i.pravatar.cc/150?img=4',
    'https://i.pravatar.cc/150?img=5',
    'https://i.pravatar.cc/150?img=6',
    'https://i.pravatar.cc/150?img=7',
    'https://i.pravatar.cc/150?img=8',
    'https://i.pravatar.cc/150?img=9',
    'https://i.pravatar.cc/150?img=10',
  ];

  static const List<String> _usernames = [
    'alex.wanderer',
    'the_daily_food',
    'urban_lens_',
    'petlover99',
    'mountain_vibes',
    'caffeinated.dev',
    'design.minimal',
    'travel.tales',
    'golden.hour.photos',
    'life.in.frames',
  ];

  static const List<String> _captions = [
    'Every mountain top is within reach if you just keep climbing. 🏔️ #adventure #nature',
    'Good food, good mood. 🍜 Found this hidden gem downtown! #foodie #eats',
    'The city never sleeps and neither do I. 📸 #urbanphotography #nightlife',
    'Saturday mornings with my best friend 🐾 #dogsofinstagram #pets',
    'Chasing sunsets and making memories. 🌅 #wanderlust #travel',
    'Coffee is my love language ☕ Starting the day right. #coffeetime',
    'Less is more. Design thinking in its purest form. ✨ #design #minimal',
    'New city, new adventures. Life is too short to stay in one place 🌍',
    'That golden hour lighting hits different 🌤️ #photography #goldenhr',
    'Capturing life one frame at a time 📷 #365project',
  ];

  static const List<String?> _locations = [
    'Dolomites, Italy',
    'Tokyo, Japan',
    'New York City',
    null,
    'Santorini, Greece',
    'Paris, France',
    null,
    'Bali, Indonesia',
    'Iceland',
    null,
  ];

  // ---------------------------------------------------------------------------
  // Stories (static — loaded once)
  // ---------------------------------------------------------------------------
  Future<List<StoryModel>> fetchStories() async {
    await Future.delayed(const Duration(milliseconds: 800));
    return [
      const StoryModel(
        id: 'own',
        username: 'Your Story',
        avatarUrl: 'https://i.pravatar.cc/150?img=11',
        isOwn: true,
      ),
      ...List.generate(
        9,
        (i) => StoryModel(
          id: 'story_$i',
          username: _usernames[i],
          avatarUrl: _avatarPool[i],
          isViewed: i < 2,
        ),
      ),
    ];
  }

  // ---------------------------------------------------------------------------
  // Posts (paginated)
  // ---------------------------------------------------------------------------

  /// Returns [_pageSize] posts for the given [page] (0-indexed).
  /// Simulates 1.5s latency on page 0, 1s on subsequent pages.
  Future<List<PostModel>> fetchPosts({required int page}) async {
    final delay = page == 0
        ? const Duration(milliseconds: 1500)
        : const Duration(milliseconds: 1000);
    await Future.delayed(delay);

    return List.generate(_pageSize, (i) {
      final globalIndex = page * _pageSize + i;
      final userIndex = globalIndex % _usernames.length;
      final imageIndex = globalIndex % _imagePool.length;

      // Every 3rd post is a carousel (2–3 images)
      final isCarousel = globalIndex % 3 == 0;
      final imageUrls = isCarousel
          ? [
              _imagePool[imageIndex],
              _imagePool[(imageIndex + 1) % _imagePool.length],
              _imagePool[(imageIndex + 2) % _imagePool.length],
            ]
          : [_imagePool[imageIndex]];

      return PostModel(
        id: 'post_${globalIndex}_${DateTime.now().millisecondsSinceEpoch}',
        user: UserModel(
          id: 'user_$userIndex',
          username: _usernames[userIndex],
          avatarUrl: _avatarPool[userIndex % _avatarPool.length],
          isVerified: userIndex % 4 == 0,
        ),
        imageUrls: imageUrls,
        caption: _captions[globalIndex % _captions.length],
        likeCount: 1000 + (globalIndex * 137) % 49000,
        commentCount: 10 + (globalIndex * 23) % 990,
        timeAgo: _timeAgo(globalIndex),
        location: _locations[globalIndex % _locations.length],
      );
    });
  }

  String _timeAgo(int index) {
    final options = ['1m', '5m', '12m', '1h', '3h', '6h', '12h', '1d', '2d'];
    return options[index % options.length];
  }
}
