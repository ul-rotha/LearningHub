import 'package:flutter/material.dart';

/// Keeps the app layout at full-screen size so the soft keyboard overlays the UI
/// instead of resizing it. Implemented purely in Flutter/Dart: no native Android
/// window configuration changes are needed.
class KeyboardOverlayViewport extends StatefulWidget {
  const KeyboardOverlayViewport({
    super.key,
    required this.media,
    required this.child,
  });

  final MediaQueryData media;
  final Widget child;

  @override
  State<KeyboardOverlayViewport> createState() =>
      _KeyboardOverlayViewportState();
}

class _KeyboardOverlayViewportState extends State<KeyboardOverlayViewport> {
  Size? _fullSize;

  @override
  Widget build(BuildContext context) {
    var media = widget.media;
    final keyboardHeight = media.viewInsets.bottom;

    if (keyboardHeight <= 0) {
      // Remember the full layout size while the keyboard is hidden.
      if (media.size.height > 0) _fullSize = media.size;
    } else if (_fullSize != null && media.size.height < _fullSize!.height) {
      // If the platform resized the view for the keyboard, keep laying out at
      // the original size so the keyboard simply covers the bottom of the UI.
      media = media.copyWith(size: _fullSize!);
    }

    return MediaQuery(
      data: media.copyWith(viewInsets: EdgeInsets.zero),
      child: widget.child,
    );
  }
}
