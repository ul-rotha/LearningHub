import 'window_setup_stub.dart' if (dart.library.io) 'window_setup_desktop.dart';

/// Initializes platform-specific window behavior, if any.
Future<void> initializeWindow() => _initializeWindow();

Future<void> _initializeWindow() => initializeWindowImpl();