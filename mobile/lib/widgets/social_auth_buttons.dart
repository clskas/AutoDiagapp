import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';

class SocialAuthButtons extends StatelessWidget {
  final void Function()? onSuccess;
  final String role;
  final String fullName;

  const SocialAuthButtons({
    super.key,
    this.onSuccess,
    this.role = 'driver',
    this.fullName = '',
  });

  Future<void> _handleAppleSignIn(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final ok = await auth.signInWithApple(role: role, fullName: fullName);
    if (!context.mounted) return;
    if (ok) {
      onSuccess?.call();
      return;
    }
    final error = auth.error ?? '';
    if (_isAppleConfigError(error)) {
      await _showAppleConfigDialog(context, error);
    }
  }

  bool _isAppleConfigError(String error) {
    final lower = error.toLowerCase();
    return lower.contains('firebase console') ||
        lower.contains('non activé') ||
        lower.contains('non configurée') ||
        lower.contains('apple developer');
  }

  Future<void> _showAppleConfigDialog(BuildContext context, String error) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Connexion Apple', style: TextStyle(fontSize: 14)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(error, style: const TextStyle(fontSize: 11)),
              const SizedBox(height: 12),
              const Text(
                'Étapes recommandées :',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                Platform.isAndroid ? _appleAndroidSteps : _appleIosSteps,
                style: const TextStyle(fontSize: 10, height: 1.45),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Compris', style: TextStyle(fontSize: 11)),
          ),
        ],
      ),
    );
  }

  static const _appleIosSteps =
      '1. Firebase Console → Authentication → Sign-in method → Apple → Activer\n'
      '2. Xcode → Runner → Signing & Capabilities → Sign in with Apple\n'
      '3. Vérifier GoogleService-Info.plist dans ios/Runner/';

  static const _appleAndroidSteps =
      'Apple Sign-In sur Android nécessite un compte Apple Developer (payant) '
      'et une configuration OAuth dans Firebase.\n\n'
      '1. Firebase Console → Authentication → Sign-in method → Apple → Activer\n'
      '2. Apple Developer → Identifiers → Services ID (ex. com.autodiag.signin)\n'
      '3. Configurer le domaine et l\'URL de redirection Firebase '
      '(authDomain.firebaseapp.com/__/auth/handler)\n'
      '4. Saisir le Services ID, Team ID et clé privée (.p8) dans Firebase\n\n'
      'Sur iOS, la connexion Apple native est plus simple. '
      'Vous pouvez aussi utiliser Google ou email/mot de passe.';

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Row(
          children: [
            Expanded(child: Divider(color: Colors.white24)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Text('ou', style: TextStyle(color: Colors.white38, fontSize: 10)),
            ),
            Expanded(child: Divider(color: Colors.white24)),
          ],
        ),
        const SizedBox(height: 12),
        _SocialButton(
          label: auth.loading ? 'Connexion Google…' : 'Continuer avec Google',
          icon: Icons.g_mobiledata,
          onPressed: auth.loading
              ? null
              : () async {
                  final ok = await auth.signInWithGoogle(role: role, fullName: fullName);
                  if (ok && context.mounted) onSuccess?.call();
                },
        ),
        const SizedBox(height: 8),
        _SocialButton(
          label: auth.loading ? 'Connexion Apple…' : 'Continuer avec Apple',
          icon: Icons.apple,
          subtitle: Platform.isAndroid
              ? 'Configuration Apple Developer + Firebase requise sur Android'
              : null,
          onPressed: auth.loading ? null : () => _handleAppleSignIn(context),
        ),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final String? subtitle;
  final VoidCallback? onPressed;

  const _SocialButton({
    required this.label,
    required this.icon,
    this.subtitle,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.white24),
              padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: Colors.white),
                const SizedBox(width: 8),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white38, fontSize: 8),
          ),
        ],
      ],
    );
  }
}
