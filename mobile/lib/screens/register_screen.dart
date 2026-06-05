import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/social_auth_buttons.dart';
import '../widgets/api_url_config_dialog.dart';

class RegisterScreen extends StatefulWidget {
  final void Function(String) go;

  const RegisterScreen({super.key, required this.go});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  String _role = 'driver';

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return ColoredBox(
      color: AppColors.vertD,
      child: SafeArea(
        minimum: const EdgeInsets.only(top: 8, bottom: 8),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight - 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: const Text(
                        'Créer un compte',
                        style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _field(_name, 'Nom complet', onChanged: (_) => setState(() {})),
                    const SizedBox(height: 10),
                    _field(_email, 'Email'),
                    const SizedBox(height: 10),
                    _field(_password, 'Mot de passe', obscure: true),
                    const SizedBox(height: 14),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Type de compte', style: TextStyle(color: Colors.white54, fontSize: 10)),
                    ),
                    const SizedBox(height: 6),
                    _roleChip('Conducteur', 'driver'),
                    _roleChip('Mécanicien pro', 'mechanic'),
                    _roleChip('Gestionnaire flotte', 'fleet_manager'),
                    if (auth.error != null) ...[
                      const SizedBox(height: 8),
                      Text(auth.error!, style: const TextStyle(color: AppColors.rouge, fontSize: 10)),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: auth.loading
                            ? null
                            : () async {
                                final ok = await auth.register(
                                  email: _email.text.trim(),
                                  password: _password.text,
                                  fullName: _name.text.trim(),
                                  role: _role,
                                );
                                if (ok && context.mounted) widget.go('connect');
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.vert,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Text(auth.loading ? 'Inscription…' : 'S\'inscrire',
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SocialAuthButtons(
                      role: _role,
                      fullName: _name.text.trim(),
                      onSuccess: () => widget.go('connect'),
                    ),
                    const SizedBox(height: 8),
                    const ApiServerConfigLink(),
                    const SizedBox(height: 6),
                    TextButton(
                      onPressed: () => widget.go('login'),
                      child: const Text('J\'ai déjà un compte', style: TextStyle(color: Colors.white70)),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label, {bool obscure = false, void Function(String)? onChanged}) {
    return TextField(
      controller: c,
      obscureText: obscure,
      onChanged: onChanged,
      style: const TextStyle(fontSize: 12),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54, fontSize: 10),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.1),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      ),
    );
  }

  Widget _roleChip(String label, String value) {
    final selected = _role == value;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        dense: true,
        tileColor: selected ? AppColors.vert.withValues(alpha: 0.3) : Colors.white.withValues(alpha: 0.05),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        title: Text(label, style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: selected ? FontWeight.w700 : FontWeight.w400)),
        trailing: selected ? const Icon(Icons.check_circle, color: AppColors.vert, size: 18) : null,
        onTap: () => setState(() => _role = value),
      ),
    );
  }
}
