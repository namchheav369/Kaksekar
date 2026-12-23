import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/l10n/farm_language.dart';
import '../core/api/api_client.dart';
import '../shared/widgets/kaksekar_brand.dart';
import '../core/auth/token_storage.dart';
import '../core/config/app_config.dart';
import '../core/demo/demo_store.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/marketplace_repository.dart';
import '../data/repositories/order_repository.dart';
import '../data/repositories/profile_repository.dart';
import '../data/repositories/payment_dashboard_repository.dart';
import '../features/orders/live_orders_page.dart';
import '../features/farmer/live_listings_page.dart';
import '../features/farmer/live_sales_page.dart';
import '../features/profile/live_profile_page.dart';
import '../features/auth/auth_prompt_sheet.dart';
import '../features/auth/live_login_page.dart';
import '../features/auth/onboarding_page.dart';
import '../shared/widgets/entry_widgets.dart';
import '../features/farmer/farmer_pages.dart';
import '../features/marketplace/live_marketplace_page.dart';
import '../features/marketplace/marketplace_page.dart';
import '../features/orders/orders_page.dart';
import '../features/profile/guest_pages.dart';
import '../features/profile/profile_page.dart';

class KaksekarApp extends StatefulWidget {
  const KaksekarApp({super.key, this.config = AppConfig.demo, this.apiClient});
  final AppConfig config;
  final ApiClient? apiClient;
  @override
  State<KaksekarApp> createState() => _KaksekarAppState();
}

class _KaksekarAppState extends State<KaksekarApp> {
  final store = DemoStore();
  final scaffoldKey = GlobalKey<ScaffoldState>();
  int tab = 0;

  final language = FarmLanguageController();
  static const _storage = FlutterSecureStorage();
  bool? _onboarded;
  bool _chooseDemo = false;
  bool _startSignIn = false;

  @override
  void initState() {
    super.initState();
    language.load();
    _loadOnboarding();
  }

  Future<void> _loadOnboarding() async {
    var complete = false;
    try {
      complete =
          (await _storage.read(key: 'kaksekar.onboardingComplete') ??
              await _storage.read(key: 'farmz.onboardingComplete')) ==
          'true';
    } on PlatformException {
      // Onboarding remains available in this launch.
    } on MissingPluginException {
      // Onboarding remains available in this launch.
    }
    if (mounted) setState(() => _onboarded = complete);
  }

  Future<void> _finishOnboarding(OnboardingResult result) async {
    if (_onboarded == true) return;
    setState(() {
      _onboarded = true;
      _chooseDemo = widget.config.isDemo;
      _startSignIn = result == OnboardingResult.signIn && !widget.config.isDemo;
    });
    try {
      await _storage.write(key: 'kaksekar.onboardingComplete', value: 'true');
    } on PlatformException {
      // The user can continue with the current launch.
    } on MissingPluginException {
      // The user can continue with the current launch.
    }
  }

  void _openDemo(DemoRole role) => setState(() {
    store.switchRole(role);
    tab = 0;
    _chooseDemo = false;
  });

  @override
  void dispose() {
    language.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: language,
    builder: (context, _) => FarmLanguage(
      controller: language,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: KaksekarBrand.name,
        theme: kaksekarTheme(khmer: language.selected == FarmLocale.khmer),
        locale: language.locale,
        supportedLocales: const [Locale('km'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Builder(
          builder: (context) {
            if (_onboarded == null) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            if (_onboarded == false) {
              return OnboardingPage(onFinished: _finishOnboarding);
            }
            if (_chooseDemo) {
              return EntryScreen(
                children: [
                  KaksekarHeading(
                    context.tr('Choose a demo account'),
                    context.tr('Explore Kaksekar with sample data.'),
                  ),
                  const SizedBox(height: 16),
                  EntryOption(
                    icon: Icons.shopping_basket_outlined,
                    title: context.tr('Buyer'),
                    subtitle: context.tr('Browse produce and place orders.'),
                    onTap: () => _openDemo(DemoRole.buyer),
                  ),
                  const SizedBox(height: 12),
                  EntryOption(
                    icon: Icons.agriculture_outlined,
                    title: context.tr('Farmer'),
                    subtitle: context.tr('List produce and manage orders.'),
                    onTap: () => _openDemo(DemoRole.farmer),
                  ),
                ],
              );
            }
            if (widget.config.isDemo) return _demo(context);
            if (widget.config.baseUrl.isNotEmpty) {
              return _LiveFlow(
                config: widget.config,
                apiClient: widget.apiClient,
                startSignIn: _startSignIn,
              );
            }
            return Scaffold(
              appBar: AppBar(actions: const [FarmLanguageButton()]),
              body: Center(
                child: Text(
                  context.tr('Kaksekar LIVE requires MOBILE_API_BASE_URL.'),
                ),
              ),
            );
          },
        ),
      ),
    ),
  );

  Widget _demo(BuildContext context) {
    final farmer = store.activeRole == DemoRole.farmer;
    final labels =
        (farmer
                ? ['Home', 'Listings', 'Orders', 'Sales', 'Profile']
                : ['Home', 'Explore', 'Orders', 'Profile'])
            .map(context.tr)
            .toList();
    final pages = farmer
        ? [
            FarmerDashboardPage(
              store: store,
              onListings: () => setState(() => tab = 1),
              onSales: () => setState(() => tab = 3),
              onOrders: () => setState(() => tab = 2),
            ),
            DemoListingsPage(store: store),
            OrdersPage(store: store),
            SalesPage(store: store),
            ProfilePage(store: store, onOrders: () => setState(() => tab = 2)),
          ]
        : [
            MarketplacePage(
              store: store,
              onExplore: () => setState(() => tab = 1),
            ),
            MarketplacePage(store: store),
            OrdersPage(store: store),
            ProfilePage(store: store, onOrders: () => setState(() => tab = 2)),
          ];
    final icons = farmer ? _farmerIcons : _buyerIcons;
    if (tab >= pages.length) tab = 0;

    return Scaffold(
      key: scaffoldKey,
      appBar: AppBar(
        title: const KaksekarWordmark(),
        actions: [
          const FarmLanguageButton(),
          if (tab == 0)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 4),
              child: IconButton(
                tooltip: context.tr('My profile'),
                onPressed: () => setState(() => tab = pages.length - 1),
                icon: CircleAvatar(
                  radius: 20,
                  backgroundImage: AssetImage(
                    farmer
                        ? 'assets/figma/farmer.png'
                        : 'assets/figma/buyer.png',
                  ),
                ),
              ),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: _FarmContent(
        child: IndexedStack(index: tab, children: pages),
      ),
      bottomNavigationBar: _FarmTabBar(
        currentIndex: tab,
        onTap: (index) => setState(() => tab = index),
        labels: labels,
        icons: icons,
      ),
      drawer: Drawer(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            children: [
              const KaksekarBrand(),
              const SizedBox(height: 12),
              Text(
                context.tr(KaksekarBrand.description),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              Text(
                context.tr('Connecting farmers and strengthening communities'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const Divider(height: 32),
              SegmentedButton<DemoRole>(
                segments: [
                  ButtonSegment(
                    value: DemoRole.buyer,
                    icon: const Icon(Icons.shopping_basket_outlined, size: 18),
                    label: Text(context.tr('Buyer')),
                  ),
                  ButtonSegment(
                    value: DemoRole.farmer,
                    icon: const Icon(Icons.agriculture_outlined, size: 18),
                    label: Text(context.tr('Farmer')),
                  ),
                ],
                selected: {store.activeRole},
                onSelectionChanged: (v) {
                  store.switchRole(v.first);
                  setState(() => tab = 0);
                  scaffoldKey.currentState?.closeDrawer();
                },
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.restart_alt_rounded),
                  title: Text(context.tr('Reset DEMO')),
                  trailing: const Icon(Icons.chevron_right_rounded, size: 18),
                  onTap: () {
                    store.reset();
                    scaffoldKey.currentState?.closeDrawer();
                  },
                ),
              ),
              const SizedBox(height: 16),
              KaksekarNoticeCard(
                icon: Icons.science_outlined,
                body: context.tr('DEMO MODE • Sample data'),
                tone: KaksekarTone.warning,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _GuestDestination { home, orders, farmerListings }

class _LiveFlow extends StatefulWidget {
  const _LiveFlow({
    required this.config,
    this.apiClient,
    required this.startSignIn,
  });
  final AppConfig config;
  final ApiClient? apiClient;
  final bool startSignIn;
  @override
  State<_LiveFlow> createState() => _LiveFlowState();
}

class _LiveFlowState extends State<_LiveFlow> {
  late final TokenStorage _tokens = TokenStorage();
  late final ApiClient client =
      widget.apiClient ??
      ApiClient(
        config: widget.config,
        tokenStorage: _tokens,
        onSessionExpired: _expireSession,
      );
  late final AuthRepository auth = AuthRepository(client, _tokens);
  late final MarketplaceRepository marketplace = MarketplaceRepository(client);
  late final OrderRepository orders = OrderRepository(client);
  late final ProfileRepository profiles = ProfileRepository(client);
  late final PaymentRepository payments = PaymentRepository(client);
  late final DashboardRepository dashboard = DashboardRepository(client);
  late final IssueRepository issues = IssueRepository(client);
  String? role;
  String? _displayName;
  int _identityLoad = 0;
  bool _sessionExpired = false;
  int acceptedOrders = 0;
  int tab = 0;

  @override
  void initState() {
    super.initState();
    _restoreSession();
    if (widget.startSignIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && role == null && !_sessionExpired) {
          _authenticateForDestination(
            _GuestDestination.home,
            startRegistration: false,
          );
        }
      });
    }
  }

  Future<void> _restoreSession() async {
    final token = await _tokens.accessToken();
    if (token == null || token.isEmpty || !mounted) return;
    final load = ++_identityLoad;
    try {
      final account = (await profiles.me()).data;
      if (!mounted || account is! Map || load != _identityLoad) return;
      final accountRole = account['role']?.toString().toUpperCase();
      if (accountRole != 'BUYER' && accountRole != 'FARMER') return;
      final name = account['fullName'];
      setState(() {
        role = accountRole;
        if (name is String && name.trim().isNotEmpty) {
          _displayName = name.trim();
        }
      });
    } catch (_) {
      // If token is invalid or offline, stay cleanly in Guest Mode.
    }
  }

  void _expireSession() {
    if (!mounted || _sessionExpired) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
    setState(() {
      role = null;
      _displayName = null;
      acceptedOrders = 0;
      tab = 0;
      _sessionExpired = true;
    });
  }

  void _applyAuthenticatedRole(
    String authenticatedRole, {
    _GuestDestination destination = _GuestDestination.home,
    bool popToRoot = false,
  }) {
    final normalized = authenticatedRole.toUpperCase();
    final isFarmer = normalized == 'FARMER';
    String? roleNotice;
    var nextTab = 0;
    switch (destination) {
      case _GuestDestination.home:
        nextTab = 0;
      case _GuestDestination.orders:
        nextTab = 2;
      case _GuestDestination.farmerListings:
        if (isFarmer) {
          nextTab = 1;
        } else {
          nextTab = 0;
          roleNotice = 'Switch to a farmer account to manage listings.';
        }
    }
    if (popToRoot && mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
    setState(() {
      role = normalized;
      _sessionExpired = false;
      tab = nextTab;
    });
    _loadDisplayName();
    if (roleNotice != null && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.tr(roleNotice))));
    }
  }

  Future<void> _authenticateForDestination(
    _GuestDestination destination, {
    required bool startRegistration,
  }) async {
    final authenticatedRole = await openAuthFlow(
      context,
      auth: auth,
      profiles: profiles,
      startRegistration: startRegistration,
    );
    if (!mounted || authenticatedRole == null) return;
    _applyAuthenticatedRole(authenticatedRole, destination: destination);
  }

  Future<void> _promptForDestination(_GuestDestination destination) async {
    final (title, subtitle, icon, preferRegister) = switch (destination) {
      _GuestDestination.orders => (
        'Sign in to view your orders',
        'Create a buyer or farmer account, or sign in to continue where you left off.',
        Icons.receipt_long_outlined,
        false,
      ),
      _GuestDestination.farmerListings => (
        'Sign in to sell on Kaksekar',
        'Create a farmer account to list produce and manage orders.',
        Icons.agriculture_outlined,
        true,
      ),
      _GuestDestination.home => (
        'Sign in to your account',
        'Create a buyer or farmer account, or sign in to continue where you left off.',
        Icons.person_outline_rounded,
        false,
      ),
    };
    final authenticatedRole = await showAuthPromptSheet(
      context,
      auth: auth,
      profiles: profiles,
      title: title,
      subtitle: subtitle,
      icon: icon,
      preferRegister: preferRegister,
    );
    if (!mounted || authenticatedRole == null) return;
    _applyAuthenticatedRole(authenticatedRole, destination: destination);
  }

  Future<bool> _requireBuyerAuth() async {
    if (role != null) {
      if (role!.toUpperCase() == 'BUYER') return true;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr('Farmer accounts cannot place buyer orders.'),
          ),
        ),
      );
      return false;
    }
    final authenticatedRole = await showAuthPromptSheet(
      context,
      auth: auth,
      profiles: profiles,
      title: 'Sign in to place an order',
      subtitle: 'Create a buyer or farmer account, or sign in to continue where you left off.',
      icon: Icons.shopping_bag_outlined,
    );
    if (!mounted || authenticatedRole == null) return false;
    final normalized = authenticatedRole.toUpperCase();
    if (normalized == 'BUYER') {
      _applyAuthenticatedRole(normalized, destination: _GuestDestination.home);
      return true;
    }
    _applyAuthenticatedRole(
      normalized,
      destination: _GuestDestination.home,
      popToRoot: true,
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr('Farmer accounts cannot place buyer orders.'),
          ),
        ),
      );
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    if (_sessionExpired) {
      return SessionExpiredPage(
        onSignIn: () => _authenticateForDestination(
          _GuestDestination.home,
          startRegistration: false,
        ),
        onGuest: () => setState(() => _sessionExpired = false),
      );
    }
    return role == null ? _guestShell() : _shell();
  }

  Future<void> _loadDisplayName() async {
    final load = ++_identityLoad;
    try {
      final account = (await profiles.me()).data;
      if (!mounted ||
          role == null ||
          account is! Map ||
          load != _identityLoad) {
        return;
      }
      final name = account['fullName'];
      if (name is String && name.trim().isNotEmpty) {
        setState(() => _displayName = name.trim());
      }
    } catch (_) {
      // The workspace remains usable while profile data is unavailable.
    }
  }

  Future<void> _logout() async {
    await auth.logout();
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
    setState(() {
      role = null;
      _displayName = null;
      acceptedOrders = 0;
      tab = 0;
    });
  }

  Widget _guestShell() {
    final pages = [
      LiveMarketplacePage(
        marketplace: marketplace,
        orders: orders,
        profiles: profiles,
        onExplore: () => setState(() => tab = 1),
        onRequireBuyerAuth: _requireBuyerAuth,
      ),
      LiveMarketplacePage(
        marketplace: marketplace,
        orders: orders,
        profiles: profiles,
        onRequireBuyerAuth: _requireBuyerAuth,
      ),
      GuestOrdersPage(
        onSignIn: () => _authenticateForDestination(
          _GuestDestination.orders,
          startRegistration: false,
        ),
        onRegister: () => _authenticateForDestination(
          _GuestDestination.orders,
          startRegistration: true,
        ),
      ),
      GuestProfilePage(
        onSignIn: () => _authenticateForDestination(
          _GuestDestination.home,
          startRegistration: false,
        ),
        onRegister: () => _authenticateForDestination(
          _GuestDestination.home,
          startRegistration: true,
        ),
        onSell: () => _promptForDestination(_GuestDestination.farmerListings),
      ),
    ];
    final labels = [
      'Home',
      'Explore',
      'Orders',
      'Profile',
    ].map(context.tr).toList();
    if (tab >= pages.length) tab = 0;
    return Scaffold(
      appBar: AppBar(
        title: const KaksekarWordmark(),
        actions: [
          const FarmLanguageButton(),
          const SizedBox(width: 6),
          TextButton(
            onPressed: () => _promptForDestination(_GuestDestination.home),
            child: Text(context.tr('Sign in')),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _FarmContent(
        child: IndexedStack(index: tab, children: pages),
      ),
      bottomNavigationBar: _FarmTabBar(
        currentIndex: tab,
        onTap: (index) => setState(() => tab = index),
        labels: labels,
        icons: _buyerIcons,
      ),
    );
  }

  Widget _shell() {
    final isFarmer = role!.toUpperCase() == 'FARMER';
    final pages = isFarmer
        ? [
            LiveSalesPage(
              dashboard: dashboard,
              marketplace: marketplace,
              orders: orders,
              active: tab == 0,
              displayName: _displayName,
              onListings: () => setState(() => tab = 1),
              onSales: () => setState(() => tab = 3),
              onOrders: () => setState(() => tab = 2),
            ),
            LiveListingsPage(marketplace: marketplace),
            LiveOrdersPage(
              orders: orders,
              payments: payments,
              issues: issues,
              farmer: true,
              active: tab == 2,
            ),
            LiveSalesPage(
              dashboard: dashboard,
              marketplace: marketplace,
              orders: orders,
              active: tab == 3,
              onListings: () => setState(() => tab = 1),
              onOrders: () => setState(() => tab = 2),
              salesOnly: true,
            ),
            LiveProfilePage(
              profiles: profiles,
              orders: orders,
              issues: issues,
              marketplace: marketplace,
              farmer: true,
              active: tab == 4,
              onListings: () => setState(() => tab = 1),
              onSales: () => setState(() => tab = 3),
              onOrders: () => setState(() => tab = 2),
              onLogout: _logout,
            ),
          ]
        : [
            LiveMarketplacePage(
              marketplace: marketplace,
              orders: orders,
              profiles: profiles,
              acceptedOrders: acceptedOrders,
              onOrders: () => setState(() => tab = 2),
              displayName: _displayName,
              onExplore: () => setState(() => tab = 1),
            ),
            LiveMarketplacePage(
              marketplace: marketplace,
              orders: orders,
              profiles: profiles,
              acceptedOrders: acceptedOrders,
              onOrders: () => setState(() => tab = 2),
            ),
            LiveOrdersPage(
              orders: orders,
              payments: payments,
              issues: issues,
              farmer: false,
              active: tab == 2,
              onAcceptedCount: (count) {
                if (count != acceptedOrders) {
                  setState(() => acceptedOrders = count);
                }
              },
            ),
            LiveProfilePage(
              profiles: profiles,
              orders: orders,
              issues: issues,
              farmer: false,
              active: tab == 3,
              onOrders: () => setState(() => tab = 2),
              onLogout: _logout,
            ),
          ];
    final labels =
        (isFarmer
                ? ['Home', 'Listings', 'Orders', 'Sales', 'Profile']
                : ['Home', 'Explore', 'Orders', 'Profile'])
            .map(context.tr)
            .toList();
    final icons = isFarmer ? _farmerIcons : _buyerIcons;
    if (tab >= pages.length) tab = 0;
    return Scaffold(
      appBar: AppBar(
        title: const KaksekarWordmark(),
        actions: [
          if (tab == 0)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: IconButton(
                tooltip: context.tr('My profile'),
                onPressed: () => setState(() => tab = pages.length - 1),
                icon: CircleAvatar(
                  backgroundColor: Theme.of(context)
                      .colorScheme
                      .primaryContainer,
                  foregroundColor: Theme.of(context).colorScheme.primary,
                  child: _displayName == null
                      ? const Icon(Icons.person_outline, size: 20)
                      : Text(_displayName!.characters.first.toUpperCase()),
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 20),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    context
                        .tr(isFarmer ? 'Farmer workspace' : 'Local market')
                        .toUpperCase(),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: _FarmContent(
        child: IndexedStack(index: tab, children: pages),
      ),
      bottomNavigationBar: _FarmTabBar(
        currentIndex: tab,
        onTap: (index) => setState(() => tab = index),
        labels: labels,
        icons: icons,
      ),
    );
  }
}

class _FarmContent extends StatelessWidget {
  const _FarmContent({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 880),
      child: SizedBox.expand(child: child),
    ),
  );
}

const _buyerIcons = ['home', 'explore', 'orders', 'profile'];
const _farmerIcons = ['home', 'listings', 'orders', 'sales', 'profile'];

class _FarmTabBar extends StatelessWidget {
  const _FarmTabBar({
    required this.currentIndex,
    required this.onTap,
    required this.labels,
    required this.icons,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<String> labels;
  final List<String> icons;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return CupertinoTheme(
      data: CupertinoThemeData(
        primaryColor: theme.colorScheme.primary,
        textTheme: CupertinoTextThemeData(
          tabLabelTextStyle: TextStyle(
            fontFamily: theme.textTheme.labelSmall?.fontFamily,
            fontFamilyFallback: theme.textTheme.labelSmall?.fontFamilyFallback,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      child: CupertinoTabBar(
        height: 62,
        iconSize: 22,
        backgroundColor: theme.colorScheme.surface,
        border: Border(
          top: BorderSide(color: theme.colorScheme.outlineVariant, width: 1),
        ),
        inactiveColor: theme.colorScheme.onSurfaceVariant,
        currentIndex: currentIndex,
        onTap: onTap,
        items: [
          for (var i = 0; i < labels.length; i++)
            BottomNavigationBarItem(
              icon: SizedBox(
                height: 28,
                child: Center(
                  child: SvgPicture.asset(
                    'assets/figma/${icons[i]}.svg',
                    width: 21,
                    height: 21,
                    colorFilter: ColorFilter.mode(
                      theme.colorScheme.onSurfaceVariant,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
              activeIcon: DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 3,
                  ),
                  child: SvgPicture.asset(
                    'assets/figma/${icons[i]}.svg',
                    width: 21,
                    height: 21,
                    colorFilter: ColorFilter.mode(
                      theme.colorScheme.primary,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
              label: labels[i],
            ),
        ],
      ),
    );
  }
}
