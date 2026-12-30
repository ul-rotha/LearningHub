import 'package:flutter/material.dart';

Future<T?> showGentleDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  bool useRootNavigator = true,
}) {
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);

  return navigator.push<T>(
    _GentleDialogRoute<T>(
      barrierDismissible: barrierDismissible,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      // The keyboard overlays the UI; do not resize or offset dialogs.
      pageBuilder: (context, animation, secondaryAnimation) =>
          SafeArea(child: themes.wrap(Builder(builder: builder))),
    ),
  );
}

class _GentleDialogRoute<T> extends RawDialogRoute<T> {
  _GentleDialogRoute({
    required super.barrierDismissible,
    required super.barrierLabel,
    required super.pageBuilder,
  }) : super(
         barrierColor: Colors.black54,
         transitionDuration: const Duration(milliseconds: 240),
         transitionBuilder: (context, animation, secondaryAnimation, child) =>
             FadeTransition(
               opacity: animation.drive(CurveTween(curve: Curves.easeInOut)),
               child: child,
             ),
       );

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 120);
}
