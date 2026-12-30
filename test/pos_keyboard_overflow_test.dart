import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pos_app/core/layout/keyboard_overlay_viewport.dart';
import 'package:pos_app/core/widgets/gentle_dialog.dart';
import 'package:pos_app/features/pos/data/sample_products.dart';
import 'package:pos_app/features/pos/pos_page.dart';
import 'package:pos_app/features/pos/providers/pos_providers.dart';
import 'package:pos_app/features/shell/models/nav_destination.dart';
import 'package:pos_app/features/shell/widgets/app_shell.dart';

void main() {
  Future<ValueNotifier<double>> pumpShell({
    required WidgetTester tester,
    required Size size,
    required double keyboardInset,
    bool withCartItem = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());
    addTearDown(() => tester.view.resetDevicePixelRatio());

    final container = ProviderContainer();
    addTearDown(container.dispose);
    if (withCartItem) {
      container.read(cartProvider.notifier).addProduct(kSampleProducts.first);
    }

    final keyboardInsetNotifier = ValueNotifier<double>(keyboardInset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: ValueListenableBuilder<double>(
          valueListenable: keyboardInsetNotifier,
          builder: (context, inset, _) => MediaQuery(
            data: MediaQueryData.fromView(
              tester.view,
            ).copyWith(viewInsets: EdgeInsets.only(bottom: inset)),
            child: MaterialApp(
              home: AppShell(
                selected: AppDestination.pos,
                child: const PosPage(),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    return keyboardInsetNotifier;
  }

  testWidgets('POS mobile layout is not resized by keyboard', (tester) async {
    final inset = await pumpShell(
      tester: tester,
      size: const Size(360, 640),
      keyboardInset: 0,
      withCartItem: true,
    );
    final normalSearchRect = tester.getRect(find.byType(TextField).first);
    final normalCartRect = tester.getRect(find.text('View Cart'));

    inset.value = 300;
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(TextField).first), normalSearchRect);
    expect(tester.getRect(find.text('View Cart')), normalCartRect);
  });

  testWidgets('POS split view is not resized by keyboard', (tester) async {
    final inset = await pumpShell(
      tester: tester,
      size: const Size(900, 600),
      keyboardInset: 0,
      withCartItem: true,
    );
    final normalSearchRect = tester.getRect(find.byType(TextField).first);

    inset.value = 280;
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(TextField).first), normalSearchRect);
  });

  testWidgets('POS small phone and landscape do not overflow with keyboard', (
    tester,
  ) async {
    await pumpShell(
      tester: tester,
      size: const Size(320, 568),
      keyboardInset: 320,
      withCartItem: true,
    );
    tester.view.physicalSize = const Size(640, 320);
    addTearDown(() => tester.view.resetPhysicalSize());
    await tester.pumpAndSettle();
  });

  testWidgets('Dialogs are not shifted up by keyboard', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());
    addTearDown(() => tester.view.resetDevicePixelRatio());

    Future<Rect> dialogRect(double keyboardInset) async {
      final media = MediaQueryData.fromView(
        tester.view,
      ).copyWith(viewInsets: EdgeInsets.only(bottom: keyboardInset));
      await tester.pumpWidget(
        MediaQuery(
          data: media,
          child: const MaterialApp(home: Scaffold(body: SizedBox.expand())),
        ),
      );
      final context = tester.element(find.byType(Scaffold));
      unawaited(
        showGentleDialog<void>(
          context: context,
          builder: (_) => const SizedBox(
            key: ValueKey('dialog-content'),
            width: 200,
            height: 200,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final rect = tester.getRect(find.byKey(const ValueKey('dialog-content')));
      Navigator.pop(context);
      await tester.pumpAndSettle();
      return rect;
    }

    final normal = await dialogRect(0);
    final withKeyboard = await dialogRect(300);
    expect(withKeyboard, normal);
  });

  testWidgets('KeyboardOverlayViewport keeps full size with keyboard open', (
    tester,
  ) async {
    final inset = ValueNotifier<double>(0);
    await tester.pumpWidget(
      ValueListenableBuilder<double>(
        valueListenable: inset,
        builder: (context, keyboard, _) => KeyboardOverlayViewport(
          media: MediaQueryData(
            size: Size(360, 640 - keyboard),
            viewInsets: EdgeInsets.only(bottom: keyboard),
          ),
          child: const MaterialApp(home: Scaffold(body: Placeholder())),
        ),
      ),
    );
    final normalSize = tester.getSize(find.byType(Scaffold));

    inset.value = 300;
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(Scaffold)), normalSize);
    expect(
      MediaQuery.viewInsetsOf(tester.element(find.byType(Scaffold))).bottom,
      0,
    );
  });
}
