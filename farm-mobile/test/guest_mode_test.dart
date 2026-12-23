import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:farm_mobile/core/api/api_client.dart';
import 'package:farm_mobile/core/config/app_config.dart';
import 'package:farm_mobile/main.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class _GuestMockAdapter implements HttpClientAdapter {
  _GuestMockAdapter({this.responses = const {}});

  final Map<String, (int, String)> responses;
  final requests = <String>[];
  Object? lastRequestData;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add('${options.method} ${options.path}');
    lastRequestData = options.data;
    final (status, body) =
        responses['${options.method} ${options.path}'] ??
        responses[options.path] ??
        (200, '{}');
    return ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, (int, String)> _publicMarketplaceResponses({
  String loginRole = 'BUYER',
}) => {
  'GET /catalog/categories': (
    200,
    '[{"id":"c1","nameKm":"បន្លែ","nameEn":"Vegetables","active":true},{"id":"c2","nameKm":"ផ្លែឈើ","nameEn":"Fruit","active":true}]',
  ),
  'GET /listings': (
    200,
    '{"content":[{"id":"listing-1","title":"Fresh tomatoes","price":2.5,"currency":"USD","availableQty":20,"unit":"kg","status":"ACTIVE","farmerId":"farmer-1","farmerName":"Sreyleak Farm","category":"Vegetables","location":"Kandal"}],"last":true}',
  ),
  'GET /profiles/farmer/farmer-1': (
    200,
    '{"userId":"farmer-1","farmName":"Sreyleak Farm","location":"Kandal","activeListings":[{"id":"listing-1","title":"Fresh tomatoes","price":2.5,"currency":"USD","availableQty":20,"unit":"kg","status":"ACTIVE","farmerId":"farmer-1","farmerName":"Sreyleak Farm","category":"Vegetables","location":"Kandal"}]}',
  ),
  'POST /auth/login': (
    200,
    '{"role":"$loginRole","accessToken":"test-access","refreshToken":"test-refresh"}',
  ),
  'POST /auth/logout': (204, ''),
  'GET /users/me': (
    200,
    '{"id":"user-1","fullName":"Sokha Meas","email":"user@example.test","role":"$loginRole"}',
  ),
  'GET /profiles/buyer/user-1': (404, '{}'),
  'GET /profiles/farmer/user-1': (404, '{}'),
  'GET /orders': (
    200,
    '[{"id":"order-1","status":"REQUESTED","requestedQty":3,"currency":"USD"}]',
  ),
  'POST /orders': (200, '{"id":"order-2","status":"REQUESTED"}'),
  'GET /listings/mine': (
    200,
    '[{"id":"listing-1","title":"Fresh tomatoes","price":2.5,"currency":"USD","availableQty":20,"unit":"kg","status":"ACTIVE"}]',
  ),
  'GET /farmer/sales': (
    200,
    '{"verifiedSales":0,"outstandingPayments":0,"completedOrders":0,"recentTransactions":[]}',
  ),
};

void main() {
  const liveConfig = AppConfig(
    mode: AppMode.live,
    baseUrl: 'https://api.example.test/api/v1',
  );

  testWidgets(
    'Welcome offers Explore Kaksekar and enters public LIVE Guest Mode with public farmer profile',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues({'kaksekar.language': 'en'});
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final client = ApiClient(config: liveConfig);
      final adapter = _GuestMockAdapter(
        responses: _publicMarketplaceResponses(),
      );
      client.dio.httpClientAdapter = adapter;
      addTearDown(() => client.dio.close(force: true));

      await tester.pumpWidget(KaksekarApp(config: liveConfig, apiClient: client));
      await tester.pumpAndSettle();

      // Splash -> Welcome screen has Explore Kaksekar
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Explore Kaksekar'), findsOneWidget);
      await tester.tap(find.text('Explore Kaksekar'));
      await tester.pumpAndSettle();

      // Public marketplace loads without calling private endpoints
      expect(find.text('Fresh tomatoes'), findsOneWidget);
      expect(adapter.requests, contains('GET /listings'));
      expect(adapter.requests, contains('GET /catalog/categories'));
      expect(adapter.requests, isNot(contains('GET /users/me')));
      expect(adapter.requests, isNot(contains('GET /orders')));

      // Open product detail and public farmer profile
      await tester.ensureVisible(find.text('Fresh tomatoes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fresh tomatoes'));
      await tester.pumpAndSettle();
      expect(find.text('Sreyleak Farm'), findsOneWidget);

      await tester.ensureVisible(find.text('Sreyleak Farm'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sreyleak Farm'));
      await tester.pumpAndSettle();

      expect(adapter.requests, contains('GET /profiles/farmer/farmer-1'));
      expect(find.text('Public farm profile'), findsOneWidget);
      expect(find.text('Sreyleak Farm'), findsWidgets);
      expect(find.text('Kandal'), findsWidgets);
    },
  );

  testWidgets(
    'Guest order request shows auth sheet, preserves quantity for BUYER, and logout returns to public marketplace',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues({
        'kaksekar.language': 'en',
        'kaksekar.onboardingComplete': 'true',
      });
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final client = ApiClient(config: liveConfig);
      final adapter = _GuestMockAdapter(
        responses: _publicMarketplaceResponses(loginRole: 'BUYER'),
      );
      client.dio.httpClientAdapter = adapter;
      addTearDown(() => client.dio.close(force: true));

      await tester.pumpWidget(KaksekarApp(config: liveConfig, apiClient: client));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Fresh tomatoes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fresh tomatoes'));
      await tester.pumpAndSettle();

      // Choose quantity 3 before signing in
      await tester.ensureVisible(find.textContaining('Quantity'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Quantity'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), '3');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Tapping Request order as guest shows reusable auth bottom sheet
      await tester.tap(find.text('Request order'));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.text('Sign in to place an order'), findsOneWidget);

      // Sign in as BUYER
      await tester.tap(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('Sign in'),
        ),
      );
      await tester.pumpAndSettle();
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'buyer@example.test');
      await tester.enterText(fields.at(1), 'secret-password');
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();

      // Returns directly to Review your request with preserved quantity & estimate (3 * 2.50 = 7.50)
      expect(find.text('Review your request'), findsOneWidget);
      expect(find.text('USD 7.50'), findsOneWidget);
      await tester.tap(find.text('Submit request'));
      await tester.pumpAndSettle();
      expect(adapter.requests, contains('POST /orders'));
      expect(adapter.lastRequestData, {
        'productId': 'listing-1',
        'quantity': 3.0,
      });

      // Logout returns user cleanly to public Guest Mode marketplace
      ScaffoldMessenger.of(tester.element(find.byType(CupertinoTabBar)))
          .clearSnackBars();
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(CupertinoTabBar),
          matching: find.text('Profile'),
        ),
      );
      await tester.pumpAndSettle();
      final logout = find.text('Log out');
      await tester.scrollUntilVisible(
        logout,
        300,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(logout);
      await tester.pumpAndSettle();
      await tester.tap(logout);
      await tester.pumpAndSettle();
      final dialog = find.byType(AlertDialog);
      await tester.tap(find.descendant(of: dialog, matching: logout));
      await tester.pumpAndSettle();

      expect(find.text('Sign in'), findsOneWidget);
      expect(find.text('Fresh tomatoes'), findsOneWidget);
    },
  );

  testWidgets(
    'Guest signing in as FARMER from buyer order request is routed to Farmer workspace with role notice',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues({
        'kaksekar.language': 'en',
        'kaksekar.onboardingComplete': 'true',
      });
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final client = ApiClient(config: liveConfig);
      final adapter = _GuestMockAdapter(
        responses: _publicMarketplaceResponses(loginRole: 'FARMER'),
      );
      client.dio.httpClientAdapter = adapter;
      addTearDown(() => client.dio.close(force: true));

      await tester.pumpWidget(KaksekarApp(config: liveConfig, apiClient: client));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Fresh tomatoes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fresh tomatoes'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Request order'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('Sign in'),
        ),
      );
      await tester.pumpAndSettle();
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'farmer@example.test');
      await tester.enterText(fields.at(1), 'secret-password');
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();

      expect(adapter.requests, isNot(contains('POST /orders')));
      expect(
        find.text('Farmer accounts cannot place buyer orders.'),
        findsOneWidget,
      );
      expect(find.text('Listings'), findsOneWidget);
    },
  );

  testWidgets(
    'Guest Orders tab sign-in preserves Orders destination for BUYER',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues({
        'kaksekar.language': 'en',
        'kaksekar.onboardingComplete': 'true',
      });
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final client = ApiClient(config: liveConfig);
      final adapter = _GuestMockAdapter(
        responses: _publicMarketplaceResponses(loginRole: 'BUYER'),
      );
      client.dio.httpClientAdapter = adapter;
      addTearDown(() => client.dio.close(force: true));

      await tester.pumpWidget(KaksekarApp(config: liveConfig, apiClient: client));
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byType(CupertinoTabBar),
          matching: find.text('Orders'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Sign in to view your orders'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(FilledButton),
          matching: find.text('Sign in'),
        ),
      );
      await tester.pumpAndSettle();
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'buyer@example.test');
      await tester.enterText(fields.at(1), 'secret-password');
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();

      expect(adapter.requests, contains('GET /orders'));
      expect(find.text('Order order-1'), findsOneWidget);
    },
  );

  testWidgets(
    'Guest Orders and Sell destinations preserve intended tabs after sign-in',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues({
        'kaksekar.language': 'en',
        'kaksekar.onboardingComplete': 'true',
      });
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final client = ApiClient(config: liveConfig);
      final adapter = _GuestMockAdapter(
        responses: _publicMarketplaceResponses(loginRole: 'FARMER'),
      );
      client.dio.httpClientAdapter = adapter;
      addTearDown(() => client.dio.close(force: true));

      await tester.pumpWidget(KaksekarApp(config: liveConfig, apiClient: client));
      await tester.pumpAndSettle();

      // Open Guest Profile -> tap Sell your harvest -> sign in as FARMER -> lands on Listings tab
      await tester.tap(
        find.descendant(
          of: find.byType(CupertinoTabBar),
          matching: find.text('Profile'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Exploring as a guest'), findsOneWidget);
      expect(find.text('Help and information'), findsOneWidget);

      await tester.tap(find.text('Sell your harvest'));
      await tester.pumpAndSettle();
      expect(find.text('Sign in to sell on Kaksekar'), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('Sign in'),
        ),
      );
      await tester.pumpAndSettle();
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'farmer@example.test');
      await tester.enterText(fields.at(1), 'secret-password');
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();

      // Landed directly on Farmer Listings tab
      expect(find.text('My produce'), findsOneWidget);
      expect(adapter.requests, contains('GET /listings/mine'));
    },
  );
}
