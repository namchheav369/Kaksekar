import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/l10n/farm_language.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/profile_repository.dart';
import '../../shared/widgets/entry_widgets.dart';
import '../../shared/widgets/kaksekar_brand.dart';
import '../../shared/widgets/personal_details_fields.dart';

enum _EntryStep { signIn, account, role, registration, setup }

class LiveLoginPage extends StatefulWidget {
  const LiveLoginPage({
    super.key,
    required this.auth,
    required this.onAuthenticated,
    this.profiles,
    this.startRegistration = false,
    this.onClose,
  });

  final AuthRepository auth;
  final ProfileRepository? profiles;
  final ValueChanged<String> onAuthenticated;
  final bool startRegistration;
  final VoidCallback? onClose;

  @override
  State<LiveLoginPage> createState() => _LiveLoginPageState();
}

class _LiveLoginPageState extends State<LiveLoginPage> {
  late _EntryStep _step = widget.startRegistration
      ? _EntryStep.account
      : _EntryStep.signIn;
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  final _farmName = TextEditingController();
  final _location = TextEditingController();
  final _displayName = TextEditingController();
  PersonalDetails _details = (fullName: '', dateOfBirth: null, sex: null);

  String? _role;
  String? _error;
  bool _busy = false;
  bool _invalidSignIn = false;
  bool get _farmer => _role == 'FARMER';

  @override
  void dispose() {
    for (final controller in [
      _email,
      _password,
      _confirmation,
      _farmName,
      _location,
      _displayName,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _go(_EntryStep step) {
    FocusScope.of(context).unfocus();
    setState(() {
      _step = step;
      _error = null;
      _invalidSignIn = false;
    });
  }

  void _checkAccount() {
    final password = _password.text;
    final error = _details.fullName.trim().isEmpty
        ? 'Enter your full name.'
        : _email.text.trim().isEmpty
        ? 'Enter your email and password.'
        : password.length < 8 || password.length > 72
        ? 'Use 8 to 72 characters for your password.'
        : _confirmation.text.isEmpty
        ? 'Confirm your password.'
        : _confirmation.text != password
        ? 'Passwords do not match.'
        : null;
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    _go(_EntryStep.role);
  }

  Future<void> _authenticate({required bool register}) async {
    if (_busy) return;
    final email = _email.text.trim();
    final password = _password.text;
    if (email.isEmpty || password.isEmpty) {
      setState(() => _error = 'Enter your email and password.');
      return;
    }
    if (register && _farmer && _farmName.text.trim().isEmpty) {
      setState(() => _error = 'Enter your farm name.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
      _invalidSignIn = false;
    });
    try {
      final data = register
          ? await widget.auth.register(
              email,
              password,
              _role!,
              fullName: _details.fullName.trim(),
              dateOfBirth: _details.dateOfBirth,
              sex: _details.sex,
            )
          : await widget.auth.login(email, password);
      if (!mounted) return;
      final role = data['role'] as String;
      _password.clear();
      _confirmation.clear();
      if (register && widget.profiles != null) {
        _role = role;
        _displayName.text = _details.fullName.trim();
        _go(_EntryStep.setup);
      } else {
        widget.onAuthenticated(role);
      }
    } on DioException catch (error) {
      if (!mounted) return;
      final data = error.response?.data;
      setState(() {
        _invalidSignIn = !register && error.response?.statusCode == 401;
        _error = _invalidSignIn
            ? 'Email or password is incorrect.'
            : data is Map && data['message'] is String
            ? data['message'] as String
            : 'Unable to complete the request. Check your details or try again.';
      });
    } on FormatException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _saveProfile() async {
    if (_busy) return;
    if (!_farmer && _displayName.text.trim().isEmpty) {
      setState(() => _error = 'Enter your display name.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final profiles = widget.profiles!;
      if (_farmer) {
        final location = _location.text.trim();
        await profiles.saveFarmerProfile(
          _farmName.text.trim(),
          location.isEmpty ? null : location,
        );
      } else {
        await profiles.saveBuyerProfile(_displayName.text.trim(), null);
      }
      if (mounted) widget.onAuthenticated(_role!);
    } on DioException {
      if (mounted) setState(() => _error = 'Could not save profile.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _emailField() => EntryField(
    key: const ValueKey('email'),
    label: context.tr('Email'),
    hint: 'name@example.com',
    controller: _email,
    enabled: !_busy,
    prefixIcon: Icons.mail_outline_rounded,
    keyboardType: TextInputType.emailAddress,
    autofillHints: const [AutofillHints.email],
  );

  Widget _passwordField({bool create = false}) => EntryField(
    key: ValueKey(create ? 'createPassword' : 'signInPassword'),
    label: context.tr(create ? 'Create password' : 'Password'),
    hint: context.tr(create ? 'At least 8 characters' : 'Enter your password'),
    controller: _password,
    enabled: !_busy,
    password: true,
    prefixIcon: Icons.lock_outline_rounded,
    invalid: _invalidSignIn,
    autofillHints: [
      create ? AutofillHints.newPassword : AutofillHints.password,
    ],
    onSubmitted: create ? null : (_) => _authenticate(register: false),
  );

  (String, String, List<Widget>, List<Widget>) _content() {
    switch (_step) {
      case _EntryStep.signIn:
        return (
          _invalidSignIn ? 'Check your sign-in details' : 'Welcome back',
          _invalidSignIn
              ? 'Email or password is incorrect.'
              : 'Sign in to your account',
          [
            _emailField(),
            _passwordField(),
            EntryOption(
              icon: Icons.language_rounded,
              title: context.tr('Language'),
              subtitle: 'English · ខ្មែរ',
              onTap: () => FarmLanguageButton.chooseLanguage(context),
            ),
          ],
          [
            _primary('Sign in', () => _authenticate(register: false)),
            _secondary('Create an account', () => _go(_EntryStep.account)),
          ],
        );
      case _EntryStep.account:
        return (
          'Create an account',
          'Start with your details, then choose a role.',
          [
            EntryField(
              label: context.tr('Full name'),
              hint: context.tr('Enter your full name.'),
              prefixIcon: Icons.person_outline_rounded,
              initialValue: _details.fullName,
              maxLength: 120,
              autofillHints: const [AutofillHints.name],
              onChanged: (name) => _details = (
                fullName: name,
                dateOfBirth: _details.dateOfBirth,
                sex: _details.sex,
              ),
            ),
            _emailField(),
            _passwordField(create: true),
            EntryField(
              label: context.tr('Confirm password'),
              prefixIcon: Icons.lock_outline_rounded,
              controller: _confirmation,
              password: true,
            ),
          ],
          [
            _primary('Continue', _checkAccount),
            _secondary('Back to sign in', () => _go(_EntryStep.signIn)),
          ],
        );
      case _EntryStep.role:
        return (
          'How will you use Kaksekar?',
          'Choose the account type that fits you.',
          [
            for (final (role, title, detail, icon) in const [
              (
                'BUYER',
                'I’m a buyer',
                'Find fresh produce for home or business.',
                Icons.shopping_basket_outlined,
              ),
              (
                'FARMER',
                'I’m a farmer',
                'List your harvest and manage orders.',
                Icons.agriculture_outlined,
              ),
            ])
              EntryOption(
                icon: icon,
                title: context.tr(title),
                subtitle: context.tr(detail),
                onTap: () {
                  _role = role;
                  _go(_EntryStep.registration);
                },
              ),
          ],
          [],
        );
      case _EntryStep.registration:
        return (
          _farmer ? 'Farmer registration' : 'Buyer registration',
          _farmer
              ? 'Tell buyers who they’re ordering from.'
              : 'Set up your shopping account.',
          [
            if (_farmer) ...[
              EntryField(
                label: context.tr('Farm name'),
                prefixIcon: Icons.storefront_outlined,
                controller: _farmName,
                enabled: !_busy,
              ),
              EntryField(
                label: context.tr('Province'),
                prefixIcon: Icons.location_on_outlined,
                controller: _location,
                enabled: !_busy,
                highlight: true,
              ),
            ] else ...[
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.person_outline_rounded),
                      title: Text(context.tr('Full name')),
                      subtitle: Text(_details.fullName),
                    ),
                    const Divider(height: 1, indent: 56),
                    ListTile(
                      leading: const Icon(Icons.shopping_basket_outlined),
                      title: Text(context.tr('Account type')),
                      subtitle: Text(context.tr('Buyer')),
                    ),
                  ],
                ),
              ),
            ],
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
                child: OptionalPersonalDetailsFields(
                  details: _details,
                  enabled: !_busy,
                  onChanged: (details) => setState(() => _details = details),
                ),
              ),
            ),
          ],
          [
            _primary(
              _farmer ? 'Set up farm profile' : 'Set up buyer profile',
              () => _authenticate(register: true),
            ),
          ],
        );
      case _EntryStep.setup:
        return (
          _farmer ? 'Set up your farm' : 'Set up your profile',
          _farmer
              ? 'This information appears on your public farm profile.'
              : 'Choose how your name appears in Kaksekar.',
          [
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.asset(
                _farmer ? 'assets/figma/farmer.png' : 'assets/figma/buyer.png',
                height: 156,
                width: double.infinity,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
            ),
            EntryField(
              label: context.tr(_farmer ? 'Farm location' : 'Display name'),
              prefixIcon: _farmer
                  ? Icons.location_on_outlined
                  : Icons.badge_outlined,
              controller: _farmer ? _location : _displayName,
              enabled: !_busy,
            ),
          ],
          [
            _primary(
              _farmer ? 'Save and open dashboard' : 'Save and browse produce',
              _saveProfile,
            ),
            _secondary('Skip', () => widget.onAuthenticated(_role!)),
          ],
        );
    }
  }

  Widget _primary(String label, VoidCallback onPressed) => FilledButton(
    onPressed: _busy ? null : onPressed,
    child: _busy
        ? const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          )
        : Text(context.tr(label)),
  );

  Widget _secondary(String label, VoidCallback onPressed) => OutlinedButton(
    onPressed: _busy ? null : onPressed,
    child: Text(context.tr(label)),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (title, detail, fields, actions) = _content();
    final back = switch (_step) {
      _EntryStep.role => _EntryStep.account,
      _EntryStep.registration => _EntryStep.role,
      _ => null,
    };
    final stepIndex = switch (_step) {
      _EntryStep.signIn => null,
      _EntryStep.account => 1,
      _EntryStep.role => 2,
      _EntryStep.registration => 3,
      _EntryStep.setup => 4,
    };
    final error = _error;
    final VoidCallback? onBack = _busy
        ? null
        : back != null
        ? () => _go(back)
        : widget.onClose;
    return EntryScreen(
      onBack: onBack,
      actions: actions,
      children: [
        if (stepIndex != null) ...[
          Row(
            spacing: 6,
            children: [
              for (var i = 1; i <= 4; i++)
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    height: 4,
                    decoration: BoxDecoration(
                      color: i <= stepIndex
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
        ],
        KaksekarHeading(
          context.tr(title),
          context.tr(detail),
          key: ValueKey(_step),
        ),
        const SizedBox(height: 6),
        for (final field in fields) ...[const SizedBox(height: 12), field],
        if (error != null) ...[
          const SizedBox(height: 14),
          Semantics(
            liveRegion: true,
            child: KaksekarNoticeCard(
              icon: Icons.error_outline_rounded,
              title: context.tr('Unable to continue'),
              body: context.tr(error),
              tone: KaksekarTone.danger,
            ),
          ),
        ],
      ],
    );
  }
}

class SessionExpiredPage extends StatelessWidget {
  const SessionExpiredPage({super.key, required this.onSignIn, this.onGuest});

  final VoidCallback onSignIn;
  final VoidCallback? onGuest;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return EntryScreen(
      showWordmark: false,
      onBack: onGuest ?? onSignIn,
      actions: [
        FilledButton(
          onPressed: onSignIn,
          child: Text(context.tr('Sign in again')),
        ),
        if (onGuest != null)
          OutlinedButton(
            onPressed: onGuest,
            child: Text(context.tr('Continue as guest')),
          ),
      ],
      children: [
        KaksekarHeading(
          context.tr('Session expired'),
          context.tr(
            'Sign in again to continue. Your orders and account details are safe.',
          ),
        ),
        const SizedBox(height: 12),
        Card(
          color: theme.colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: SvgPicture.asset('assets/figma/lock.svg'),
                ),
                Text(
                  context.tr('Your session has ended'),
                  style: theme.textTheme.headlineSmall,
                ),
                Text(context.tr('Sign in to access your Kaksekar account.')),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
