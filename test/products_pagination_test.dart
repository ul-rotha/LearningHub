import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/core/localization/app_language.dart';
import 'package:pos_app/core/localization/locale_provider.dart';
import 'package:pos_app/features/pos/data/sample_products.dart';
import 'package:pos_app/features/products/logic/product_fake_api.dart';
import 'package:pos_app/features/products/logic/product_providers.dart';
import 'package:pos_app/features/products/ui/products_page.dart';

void main() {
  group('ProductFakeApi.getProductsPage', () {
    test('slices products into pages and reports total', () async {
      final pageSize = ProductFakeApi.defaultPageSize;
      final first = await ProductFakeApi.getProductsPage(page: 1, pageSize: pageSize);
      final second = await ProductFakeApi.getProductsPage(page: 2, pageSize: pageSize);

      expect(first.total, kSampleProducts.length);
      expect(first.items, hasLength(pageSize));
      expect(first.page, 1);
      expect(first.hasMore, isTrue);
      expect(second.items, hasLength(pageSize));
      expect(second.page, 2);
      expect(first.items, kSampleProducts.sublist(0, pageSize));
      expect(second.items, kSampleProducts.sublist(pageSize, pageSize * 2));
    });

    test('filters before paginating and clamps out-of-range pages', () async {
      final filtered = await ProductFakeApi.getProductsPage(page: 1, pageSize: 5, category: 'Coffee', query: 'COF');
      final coffeeCount = kSampleProducts.where((p) => p.category == 'Coffee' && p.sku.contains('COF')).length;

      expect(filtered.total, coffeeCount);
      expect(filtered.items.every((p) => p.category == 'Coffee'), isTrue);
      expect(filtered.hasMore, coffeeCount > 5);

      final last = await ProductFakeApi.getProductsPage(page: 999, pageSize: 12, category: 'Coffee', query: 'COF');
      expect(last.items, hasLength(coffeeCount % 12));
      expect(last.hasMore, isFalse);
    });
  });

  group('productPagedListProvider', () {
    test('loadMore accumulates pages and filters reset to page 1', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await container.read(productPagedListProvider.future);
      var page = container.read(productPagedListProvider).value!;
      expect(page.items, hasLength(ProductPagedList.pageSize));
      expect(page.total, kSampleProducts.length);
      expect(page.hasMore, isTrue);

      await container.read(productPagedListProvider.notifier).loadMore();
      page = container.read(productPagedListProvider).value!;
      expect(page.items, hasLength(ProductPagedList.pageSize * 2));
      expect(page.page, 2);
      expect(page.hasMore, isTrue);

      container.read(productCategoryFilterProvider.notifier).select('Coffee');
      await Future<void>.delayed(ProductFakeApi.latency + const Duration(milliseconds: 100));
      page = container.read(productPagedListProvider).value!;
      expect(page.page, 1);
      expect(page.items.every((p) => p.category == 'Coffee'), isTrue);
      expect(page.total, kSampleProducts.where((p) => p.category == 'Coffee').length);
    });
  });

  testWidgets('ProductsPage loads the next page when scrolled to bottom', (tester) async {
    tester.view.physicalSize = const Size(1280, 600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer(overrides: [appLocaleProvider.overrideWithValue(AppLanguage.english)]);
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: ProductsPage())),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    final initialPage = container.read(productPagedListProvider).value!;
    expect(initialPage.items, hasLength(ProductPagedList.pageSize));

    final scrollable = tester.widgetList<Scrollable>(find.byType(Scrollable)).firstWhere((s) => s.controller?.position.axis == Axis.vertical);
    scrollable.controller!.jumpTo(scrollable.controller!.position.maxScrollExtent);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    final nextPage = container.read(productPagedListProvider).value!;
    expect(nextPage.page, 2);
    expect(nextPage.items, hasLength(ProductPagedList.pageSize * 2));
  });
}
