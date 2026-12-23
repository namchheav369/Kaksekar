import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/profile_repository.dart';
import '../../shared/widgets/kaksekar_brand.dart';
import 'live_login_page.dart';

enum _AuthSheetChoice { signIn, register }

Future<String?> showAuthPromptSheet(
  BuildContext context, {
  required AuthRepository auth,
  ProfileRepository? profiles,
  required String title,
  required String subtitle,
  IconData icon = Icons.lock_open_rounded,
  bool preferRegister = false,
}) async {
  final choice = await showModalBottomSheet<_AuthSheetChoice>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 480),
    builder: (sheetContext) {
      final theme = Theme.of(sheetContext);
      final signInButton = FilledButton(
        onPressed: () => Navigator.pop(sheetContext, _AuthSheetChoice.signIn),
        child: Text(sheetContext.tr('Sign in')),
      );
      final registerButton = OutlinedButton(
        onPressed: () => Navigator.pop(sheetContext, _AuthSheetChoice.register),
        child: Text(sheetContext.tr('Create an account')),
      );
      return SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, size: 24, color: theme.colorScheme.primary),
                ),
              ),
              const SizedBox(height: 14),
              KaksekarHeading(sheetContext.tr(title), sheetContext.tr(subtitle)),
              const SizedBox(height: 20),
              if (preferRegister) ...[
                FilledButton(
                  onPressed: () =>
                      Navigator.pop(sheetContext, _AuthSheetChoice.register),
                  child: Text(sheetContext.tr('Create an account')),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () =>
                      Navigator.pop(sheetContext, _AuthSheetChoice.signIn),
                  child: Text(sheetContext.tr('Sign in')),
                ),
              ] else ...[
                signInButton,
                const SizedBox(height: 10),
                registerButton,
              ],
              const SizedBox(height: 6),
              TextButton(
                onPressed: () => Navigator.pop(sheetContext),
                child: Text(sheetContext.tr('Continue browsing')),
              ),
            ],
          ),
        ),
      );
    },
  );
  if (choice == null || !context.mounted) return null;
  return openAuthFlow(
    context,
    auth: auth,
    profiles: profiles,
    startRegistration: choice == _AuthSheetChoice.register,
  );
}

Future<String?> openAuthFlow(
  BuildContext context, {
  required AuthRepository auth,
  ProfileRepository? profiles,
  bool startRegistration = false,
}) => Navigator.of(context).push<String>(
  MaterialPageRoute(
    builder: (routeContext) => LiveLoginPage(
      auth: auth,
      profiles: profiles,
      startRegistration: startRegistration,
      onClose: () => Navigator.pop(routeContext),
      onAuthenticated: (role) => Navigator.pop(routeContext, role),
    ),
  ),
);
