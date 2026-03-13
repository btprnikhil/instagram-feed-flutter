# 📱 Instagram Feed Clone — Flutter UI/UX Challenge

A pixel-perfect, production-grade replication of the Instagram Home Feed, built for the ZREX Flutter internship challenge.

---

## ✨ Feature Checklist

| Requirement | Status |
|---|---|
| Top bar: Logo, Notifications, Messages | ✅ |
| Stories tray with gradient rings | ✅ |
| Post feed with correct spacing/typography | ✅ |
| **Carousel** with smooth paging + dot indicator | ✅ |
| **Pinch-to-Zoom** overlay + snap-back animation | ✅ |
| **Like** heart toggle (stateful + bounce animation) | ✅ |
| **Save** bookmark toggle (stateful) | ✅ |
| Double-tap to like (with heart pop animation) | ✅ |
| Unimplemented buttons → custom Snackbar (3 s) | ✅ |
| **Shimmer** loading state (1.5 s delay) | ✅ |
| **Infinite scroll** pagination (trigger 2 posts from bottom) | ✅ |
| `PostRepository` with `Future`-based data layer | ✅ |
| `cached_network_image` for memory + disk caching | ✅ |
| No bundled assets — all images via public URLs | ✅ |
| Dark mode support (system-aware) | ✅ |
| Pull-to-refresh | ✅ |
| Error state with retry | ✅ |

---

## 🏗️ Architecture & State Management

### State Management: **Riverpod**

**Why Riverpod over Bloc / Provider?**

| Concern | Riverpod advantage |
|---|---|
| **Compile-time safety** | Providers are typed and verified at compile time — no runtime `ProviderNotFoundException` surprises |
| **No BuildContext required** | Providers can be read/watched from anywhere without needing a `BuildContext`, making business logic fully testable |
| **Lazy initialisation** | Providers are only created when first accessed, keeping startup fast |
| **Scoped invalidation** | `ref.invalidate()` / `ref.refresh()` give granular control without rebuilding the entire tree |
| **Family / AutoDispose** | Built-in support for parameterised + auto-disposing providers; ideal for per-post state in a long list |

For this project, Riverpod specifically provides:
- `StateNotifierProvider<FeedNotifier, FeedState>` — owns the full feed lifecycle (initial load, pagination, optimistic like/save toggles)
- `FutureProvider<List<StoryModel>>` — declarative async stories fetch with automatic loading/error handling
- `Provider<PostRepository>` — injectable singleton repository available anywhere in the tree

### Folder structure

```
lib/
├── main.dart                  # App entry, MaterialApp, ProviderScope
├── models/
│   ├── post_model.dart        # PostModel, UserModel (Equatable, copyWith)
│   └── story_model.dart       # StoryModel
├── services/
│   └── post_repository.dart   # Data layer — mock API with simulated latency
├── providers/
│   └── feed_provider.dart     # FeedNotifier, FeedState, storiesProvider
├── widgets/
│   ├── instagram_app_bar.dart # Top bar (Logo, Notifications, DMs)
│   ├── stories_tray.dart      # Horizontal stories list + shimmer
│   ├── post_card.dart         # Full post card: header, media, actions, caption
│   ├── shimmer_post_card.dart # Skeleton placeholder matching PostCard layout
│   └── pinch_to_zoom.dart     # GestureDetector overlay zoom implementation
└── screens/
    └── home_screen.dart       # Main screen: CustomScrollView + pagination logic
```

---

## 🚀 Running the App

### Prerequisites

- Flutter SDK **≥ 3.0.0** (`flutter --version`)
- Dart SDK **≥ 3.0.0**
- Internet connection (images fetched from Unsplash + pravatar.cc)

### Steps

```bash
# 1. Clone the repository
git clone https://github.com/<your-username>/instagram-feed-flutter.git
cd instagram-feed-flutter

# 2. Install dependencies
flutter pub get

# 3. Run on a connected device / emulator
flutter run

# 4. (Optional) Build release APK
flutter build apk --release
```

> **Note:** No additional setup is needed. There are no `.env` files, no Firebase, and no bundled assets.

---

## 📐 Key Implementation Notes

### Pinch-to-Zoom
The zoom effect is implemented without any third-party package:

1. `GestureDetector` with `onScaleStart/Update/End` captures raw pointer events.
2. On `scaleStart` (≥2 fingers), we use `RenderBox.localToGlobal` to capture the widget's exact screen `Rect` and insert an `OverlayEntry` positioned identically over it.
3. The original widget is hidden (`Opacity(0.0)`) while the overlay floats above all UI.
4. On `scaleEnd`, an `AnimationController` drives a `TweenSequence` that returns scale to `1.0` and offset to `Offset.zero` with an `easeOut` curve — creating the signature "snap back" feel.

### Infinite Scroll
The `ScrollController` listener fires when `pixels >= maxScrollExtent - 1200` (approximately 2 posts before the list end). `FeedNotifier.loadMore()` is guarded by `isLoadingMore` and `hasReachedMax` flags so it never fires concurrently.

### Shimmer Loading
`ShimmerPostCard` mirrors **exactly** the padding, heights, and layout of a real `PostCard`. This prevents any layout shift ("jank") when real content replaces the placeholder.

### Optimistic UI
Like and Save toggles update the local `FeedState` immediately (no server round-trip). If this were a real app, a failed API call would revert the state.

---

## 🎥 Demo

> _Screen recording link: [Loom / MP4](#)_
>
> The recording demonstrates:
> 1. Shimmer loading state (1.5 s)
> 2. Smooth infinite scrolling
> 3. Pinch-to-Zoom with snap-back animation
> 4. Like / Save toggle interactions
> 5. Carousel swiping with dot indicator
> 6. Dark mode

---

## 📦 Dependencies

| Package | Purpose |
|---|---|
| `flutter_riverpod` | State management |
| `cached_network_image` | Image caching (memory + disk) |
| `shimmer` | Shimmer loading effect |
| `smooth_page_indicator` | Carousel dot indicator |
| `equatable` | Value equality for models |
| `uuid` | Unique post IDs |

---

## 👨‍💻 Author

Built with care for the ZREX Flutter UI/UX Challenge.
