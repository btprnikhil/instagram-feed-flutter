// lib/widgets/pinch_to_zoom.dart

import 'package:flutter/material.dart';

/// Provides a pinch-to-zoom overlay effect.
/// When the user pinches, the widget scales in an overlay that floats above
/// the entire UI. On release, it animates back to scale 1.0.
class PinchToZoom extends StatefulWidget {
  final Widget child;

  const PinchToZoom({super.key, required this.child});

  @override
  State<PinchToZoom> createState() => _PinchToZoomState();
}

class _PinchToZoomState extends State<PinchToZoom>
    with SingleTickerProviderStateMixin {
  // Current scale & focal offset while zooming
  double _scale = 1.0;
  Offset _focalPoint = Offset.zero;
  Offset _panOffset = Offset.zero;

  bool _isZooming = false;
  OverlayEntry? _overlayEntry;

  // For tracking position on screen
  final GlobalKey _childKey = GlobalKey();

  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _offsetAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _overlayEntry?.remove();
    super.dispose();
  }

  // Returns the global Rect of the child widget
  Rect? _getWidgetRect() {
    final renderBox =
        _childKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return null;
    final offset = renderBox.localToGlobal(Offset.zero);
    return offset & renderBox.size;
  }

  void _showOverlay(Rect rect) {
    _overlayEntry = OverlayEntry(
      builder: (_) => _ZoomOverlay(
        rect: rect,
        child: widget.child,
        scale: _scale,
        panOffset: _panOffset,
      ),
    );
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _updateOverlay() {
    _overlayEntry?.markNeedsBuild();
  }

  void _onScaleStart(ScaleStartDetails details) {
    if (details.pointerCount < 2) return;

    final rect = _getWidgetRect();
    if (rect == null) return;

    setState(() => _isZooming = true);
    _focalPoint = details.focalPoint;
    _panOffset = Offset.zero;
    _showOverlay(rect);
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    if (!_isZooming) return;

    _scale = details.scale.clamp(1.0, 5.0);
    _panOffset = details.focalPoint - _focalPoint;

    _updateOverlay();
  }

  void _onScaleEnd(ScaleEndDetails details) {
    if (!_isZooming) return;

    // Snap back animation
    _scaleAnimation = Tween<double>(begin: _scale, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _offsetAnimation =
        Tween<Offset>(begin: _panOffset, end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _controller.forward(from: 0).then((_) {
      _overlayEntry?.remove();
      _overlayEntry = null;
      setState(() {
        _isZooming = false;
        _scale = 1.0;
        _panOffset = Offset.zero;
      });
    });

    _scaleAnimation.addListener(() {
      _scale = _scaleAnimation.value;
      _panOffset = _offsetAnimation.value;
      _updateOverlay();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onScaleStart: _onScaleStart,
      onScaleUpdate: _onScaleUpdate,
      onScaleEnd: _onScaleEnd,
      child: Opacity(
        // Fade out the original while zooming
        opacity: _isZooming ? 0.0 : 1.0,
        child: KeyedSubtree(key: _childKey, child: widget.child),
      ),
    );
  }
}

/// The floating overlay that shows the zoomed image above all other widgets.
class _ZoomOverlay extends StatelessWidget {
  final Rect rect;
  final Widget child;
  final double scale;
  final Offset panOffset;

  const _ZoomOverlay({
    required this.rect,
    required this.child,
    required this.scale,
    required this.panOffset,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: rect.left + panOffset.dx,
      top: rect.top + panOffset.dy,
      width: rect.width,
      height: rect.height,
      child: Transform.scale(
        scale: scale,
        child: Material(
          color: Colors.transparent,
          child: child,
        ),
      ),
    );
  }
}
