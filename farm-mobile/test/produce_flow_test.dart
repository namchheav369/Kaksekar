import 'package:farm_mobile/shared/widgets/kaksekar_brand.dart';
import 'package:farm_mobile/shared/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:farm_mobile/features/orders/test_payment_views.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() async {
    await (FontLoader(
      'Inter',
    )..addFont(rootBundle.load('assets/Inter.ttf'))).load();
  });
  testWidgets(
    'TEST payment requires an explicit confirmation and preserves edits',
    (tester) async {
      (String, double)? sent;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (c) => TextButton(
                onPressed: () async {
                  sent = await collectTestReport(
                    c,
                    'Order 1',
                    'TEST-A',
                    12,
                    'USD',
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      Future<void> tap(String label) async {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }

      await tap('Open');
      await tester.enterText(find.byType(TextFormField).last, '-1');
      await tap('Continue');
      expect(find.text('Enter a valid amount.'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).last, '12');
      await tap('Continue');
      expect(sent, isNull);
      await tap('Edit report');
      await tester.enterText(find.byType(TextFormField).first, 'TEST-B');
      await tap('Continue');
      await tap('Confirm report');
      expect(sent, ('TEST-B', 12.0));
    },
  );
  for (final width in [320, 390, 480]) {
    testWidgets('Buyer checks stock and reviews before submitting at $width', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width.toDouble(), 844);
      tester.view.padding = const FakeViewPadding(top: 44, bottom: 34);
      addTearDown(tester.view.reset);
      double? sent;
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: kaksekarTheme(),
          home: Scaffold(
            body: ListView(
              children: [
                ListingCard(
                  title: 'Vine tomatoes',
                  farmer: 'Sreyleak Farm',
                  location: 'Kandal',
                  description: 'Vine-ripened tomatoes, hand-picked this week.',
                  detail: 'Kandal Province · Vegetables',
                  price: 'USD 1.20 / kg',
                  stock: '24 kg available',
                  actionLabel: 'Order',
                  onAction: (v) => sent = v,
                  available: 24,
                  unit: 'kg',
                  currency: 'USD',
                  unitPrice: 1.2,
                  imageAsset: 'assets/figma/tomatoes.png',
                ),
              ],
            ),
          ),
        ),
      );
      await tester.runAsync(
        () async => precacheImage(
          const AssetImage('assets/figma/tomatoes.png'),
          tester.element(find.byType(ListingCard)),
        ),
      );
      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      await tap(find.text('Vine tomatoes'));
      if (width == 390 && const bool.fromEnvironment('CAPTURE')) {
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('../build/detail.png'),
        );
      }
      await tap(find.textContaining('Quantity'));
      await tester.enterText(find.byType(TextFormField), '30');
      await tap(find.text('Continue'));
      expect(find.text('Not enough stock'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), '9');
      await tap(find.byTooltip('Add'));
      await tap(find.text('Continue'));
      await tap(find.text('Request order'));
      expect(sent, isNull);
      expect(find.text('USD 12.00'), findsOneWidget);
      if (width == 390 && const bool.fromEnvironment('CAPTURE')) {
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('../build/review.png'),
        );
      }
      await tap(find.text('Submit request'));
      expect(sent, 10);
    });
  }
}
