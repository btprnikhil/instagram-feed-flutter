// lib/widgets/instagram_app_bar.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class InstagramAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onNotificationTap;
  final VoidCallback? onMessageTap;

  const InstagramAppBar({
    super.key,
    this.onNotificationTap,
    this.onMessageTap,
  });

  @override
  Size get preferredSize => const Size.fromHeight(44);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppBar(
      backgroundColor:
          isDark ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
      elevation: 0,
      scrolledUnderElevation: 0.5,
      systemOverlayStyle: isDark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      titleSpacing: 16,
      title: _InstagramLogo(isDark: isDark),
      actions: [
        // Notifications (heart icon)
        IconButton(
          onPressed: onNotificationTap,
          icon: Icon(
            Icons.favorite_border,
            color: isDark ? Colors.white : Colors.black,
            size: 26,
          ),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
        ),
        // Direct Messages (paper plane)
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: IconButton(
            onPressed: onMessageTap,
            icon: Icon(
              Icons.send_outlined,
              color: isDark ? Colors.white : Colors.black,
              size: 26,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          ),
        ),
      ],
    );
  }
}

/// Renders the Instagram wordmark using a custom font-style Text widget.
/// In production you'd use the actual Instagram font; here we approximate it.
class _InstagramLogo extends StatelessWidget {
  final bool isDark;
  const _InstagramLogo({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Text(
      'Instagram',
      style: TextStyle(
        fontFamily: 'Billabong', // Closest free approximation
        fontSize: 30,
        color: isDark ? Colors.white : Colors.black,
        fontWeight: FontWeight.w400,
        height: 1.0,
      ),
    );
  }
}
