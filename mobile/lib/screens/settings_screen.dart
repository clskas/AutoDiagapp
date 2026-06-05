import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../widgets/status_bar.dart';
import '../widgets/top_bar.dart';
import '../widgets/card.dart';
import '../widgets/nav_bar.dart';
import '../widgets/badge.dart' as b;
import '../providers/subscription_provider.dart';
import '../config/api_config.dart';
import '../providers/storage_provider.dart';
import '../widgets/api_url_config_dialog.dart';
import '../providers/dtc_provider.dart';
import '../providers/translation_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/vehicle_provider.dart';
import '../services/vehicle_profile_service.dart';
import '../utils/role_access.dart';

class SettingsScreen extends StatelessWidget {
  final void Function(String) go;

  const SettingsScreen({super.key, required this.go});

  @override
  Widget build(BuildContext context) {
    final sp = context.watch<StorageProvider>();
    final dtc = context.read<DtcProvider>();
    final tp = context.watch<TranslationProvider>();
    final auth = context.watch<AuthProvider>();
    final vehicle = context.watch<VehicleProvider>();
    final profile = vehicle.activeProfile;

    return Column(
      children: [
        const StatusBar(),
        TopBar(title: tp.tr('settings.title'), subtitle: tp.tr('settings.subtitle'), go: go),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: ListView(
              children: [
                _sectionCard(
                  title: 'Compte',
                  children: [
                    if (auth.isLoggedIn) ...[
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  auth.user?.fullName.isNotEmpty == true
                                      ? auth.user!.fullName
                                      : auth.user?.email ?? '',
                                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  auth.user?.email ?? '',
                                  style: const TextStyle(fontSize: 9, color: AppColors.gris),
                                ),
                              ],
                            ),
                          ),
                          b.AppBadge(
                            text: RoleAccess.roleBadgeShort(auth.user),
                            variant: RoleAccess.roleBadgeVariant(auth.user),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        RoleAccess.roleLabelFr(auth.user),
                        style: const TextStyle(color: AppColors.gris, fontSize: 9),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => _confirmLogout(context, auth),
                          icon: const Icon(Icons.logout, size: 14, color: AppColors.rouge),
                          label: const Text('Se déconnecter', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.rouge,
                            side: const BorderSide(color: AppColors.rouge),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                    ] else
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => go('login'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.vert,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                          child: const Text('Se connecter / Créer un compte', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                _sectionCard(
                  title: 'Serveur API',
                  children: [
                    Text(
                      'Backend : ${sp.apiDisplayHost}',
                      style: const TextStyle(color: AppColors.gris, fontSize: 9),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ex. ${ApiConfig.suggestedHost} (PC sur le même Wi‑Fi)',
                      style: const TextStyle(color: AppColors.gris, fontSize: 8),
                    ),
                    TextButton(
                      onPressed: () => promptAndSaveApiBaseUrl(context, showSnackBar: true),
                      child: const Text('Modifier l\'URL API', style: TextStyle(fontSize: 9)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _sectionCard(
                  title: tp.tr('settings.preferences'),
                  children: [
                    SwitchListTile(
                      title: Text(tp.tr('settings.imperial'), style: const TextStyle(color: AppColors.noir, fontSize: 10)),
                      subtitle: Text(tp.tr('settings.imperial_desc'), style: const TextStyle(color: AppColors.gris, fontSize: 9)),
                      value: sp.imperialUnits,
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      activeColor: AppColors.vert,
                      onChanged: sp.setImperialUnits,
                    ),
                    const Divider(height: 1, color: Color(0xFFF0F0F0)),
                    SwitchListTile(
                      title: Text(tp.tr('settings.dark'), style: const TextStyle(color: AppColors.noir, fontSize: 10)),
                      subtitle: Text(tp.tr('settings.dark_desc'), style: const TextStyle(color: AppColors.gris, fontSize: 9)),
                      value: sp.darkMode,
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      activeColor: AppColors.vert,
                      onChanged: sp.setDarkMode,
                    ),
                    const Divider(height: 1, color: Color(0xFFF0F0F0)),
                    ListTile(
                      title: Text(tp.tr('settings.language'), style: const TextStyle(color: AppColors.noir, fontSize: 10)),
                      subtitle: Text(tp.currentLocale == 'fr' ? 'Français' : 'English', style: const TextStyle(color: AppColors.gris, fontSize: 9)),
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      trailing: const Icon(Icons.chevron_right, color: AppColors.gris, size: 18),
                      onTap: () async {
                        final newLocale = tp.currentLocale == 'fr' ? 'en' : 'fr';
                        tp.setLocale(newLocale);
                        await sp.setLocale(newLocale);
                      },
                    ),
                    const Divider(height: 1, color: Color(0xFFF0F0F0)),
                    Text(
                      'Profil véhicule appris — ${profile.sessionCount} session(s)',
                      style: const TextStyle(color: AppColors.gris, fontSize: 9),
                    ),
                    if (profile.baselines.containsKey('temp'))
                      Text(
                        'Liquide refroidissement: ~${profile.baselines['temp']!.mean.toStringAsFixed(1)}°C (±${profile.baselines['temp']!.stdDev.toStringAsFixed(1)})',
                        style: const TextStyle(color: AppColors.gris, fontSize: 9),
                      ),
                    TextButton(
                      onPressed: () async {
                        await context.read<VehicleProfileService>().resetProfile(vehicle.activeVehicle?.id ?? 'default');
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Profil réinitialisé'), duration: Duration(seconds: 2)),
                          );
                        }
                      },
                      child: const Text('Réinitialiser l\'apprentissage', style: TextStyle(fontSize: 9)),
                    ),
                    const Divider(height: 1, color: Color(0xFFF0F0F0)),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _confirmClearHistory(context, dtc, tp),
                        icon: const Icon(Icons.delete_outline, size: 14),
                        label: Text(tp.tr('settings.clear_history'), style: const TextStyle(fontSize: 10)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.rouge,
                          side: const BorderSide(color: AppColors.rouge),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (auth.isAdmin) ...[
                  _sectionCard(
                    title: 'Administration',
                    children: [
                      const Text(
                        'Panneau web admin (gestion utilisateurs, flottes, KPIs).',
                        style: TextStyle(color: AppColors.gris, fontSize: 9),
                      ),
                      const SizedBox(height: 6),
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Ouvrir l\'admin web', style: TextStyle(fontSize: 10)),
                        subtitle: Text(
                          '${ApiConfig.adminWebUrl(context.read<StorageProvider>().apiBaseUrl)}/admin/',
                          style: const TextStyle(fontSize: 8, color: AppColors.gris),
                        ),
                        trailing: const Icon(Icons.open_in_new, size: 16, color: AppColors.vert),
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Admin : ${ApiConfig.adminWebUrl(context.read<StorageProvider>().apiBaseUrl)}/admin/',
                              ),
                              duration: const Duration(seconds: 4),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                _sectionCard(
                  title: 'Abonnement',
                  children: [
                    Builder(
                      builder: (ctx) {
                        final sub = ctx.watch<SubscriptionProvider>();
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              sub.current.planName,
                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Mécanicien Pro et Flotte Premium via Google Play / App Store.',
                              style: TextStyle(color: AppColors.gris, fontSize: 8),
                            ),
                            TextButton(
                              onPressed: () => go('subscription'),
                              child: const Text('Gérer mon abonnement', style: TextStyle(fontSize: 9)),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _sectionCard(
                  title: tp.tr('settings.about'),
                  children: [
                    _aboutRow(tp.tr('settings.version'), '1.0.0'),
                    _aboutRow(tp.tr('settings.build'), '2026.06'),
                    _aboutRow(tp.tr('settings.developer'), 'AutoDiag Team'),
                    _aboutRow(tp.tr('settings.contact'), 'support@autodiag.app', isLast: true),
                  ],
                ),
                const SizedBox(height: 8),
                _sectionCard(
                  title: 'Légal & outils',
                  children: [
                    if (auth.isMechanic)
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Test compatibilité ELM327', style: TextStyle(fontSize: 10)),
                        trailing: const Icon(Icons.chevron_right, size: 18, color: AppColors.gris),
                        onTap: () => go('elm327'),
                      ),
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Mentions légales & confidentialité', style: TextStyle(fontSize: 10)),
                      trailing: const Icon(Icons.chevron_right, size: 18, color: AppColors.gris),
                      onTap: () => go('legal'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        NavBar(active: 'home', go: go),
      ],
    );
  }

  Widget _sectionCard({required String title, required List<Widget> children}) {
    return CardWidget(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: AppColors.noir, fontSize: 11, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context, AuthProvider auth) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Se déconnecter', style: TextStyle(fontSize: 13)),
        content: const Text('Voulez-vous vraiment vous déconnecter de ce compte ?', style: TextStyle(fontSize: 10)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler', style: TextStyle(fontSize: 10))),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Se déconnecter', style: TextStyle(color: AppColors.rouge, fontSize: 10))),
        ],
      ),
    );
    if (confirm == true) {
      await auth.logout();
      go('login');
    }
  }

  Future<void> _confirmClearHistory(BuildContext context, DtcProvider dtc, TranslationProvider tp) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tp.tr('settings.data'), style: const TextStyle(fontSize: 13)),
        content: Text(tp.tr('settings.clear_confirm'), style: const TextStyle(fontSize: 10)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler', style: TextStyle(fontSize: 10))),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Effacer', style: TextStyle(color: AppColors.rouge, fontSize: 10))),
        ],
      ),
    );
    if (confirm == true) {
      await dtc.clearHistory();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tp.tr('settings.clear_done')), duration: const Duration(seconds: 2)),
        );
      }
    }
  }

  Widget _aboutRow(String label, String value, {bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 5),
      decoration: BoxDecoration(
        border: isLast ? null : const Border(bottom: BorderSide(color: Color(0xFFF0F0F0), width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.gris, fontSize: 10)),
          Text(value, style: const TextStyle(color: AppColors.noir, fontSize: 10, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
