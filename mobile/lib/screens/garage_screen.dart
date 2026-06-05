import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../widgets/status_bar.dart';
import '../widgets/top_bar.dart';
import '../widgets/nav_bar.dart';
import '../widgets/card.dart';
import '../widgets/badge.dart' as b;
import '../providers/garage_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/mechanic_dossier_provider.dart';
import '../services/garage_service.dart';
import '../providers/subscription_provider.dart';
import '../providers/translation_provider.dart';
import '../models/customer_vehicle.dart';

class GarageScreen extends StatefulWidget {
  final void Function(String) go;

  const GarageScreen({super.key, required this.go});

  @override
  State<GarageScreen> createState() => _GarageScreenState();
}

class _GarageScreenState extends State<GarageScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.read<AuthProvider>().isMechanic) {
        context.read<MechanicDossierProvider>().load();
        context.read<SubscriptionProvider>().load();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final gp = context.watch<GarageProvider>();
    final tp = context.watch<TranslationProvider>();
    final auth = context.watch<AuthProvider>();
    final dossier = context.watch<MechanicDossierProvider>();
    final subscription = context.watch<SubscriptionProvider>();
    final garages = gp.searchQuery.isNotEmpty ? gp.results : gp.all;
    final certCount = gp.certified.length;
    final showProBanner = auth.isMechanic && !subscription.hasProAccess;

    return Column(
      children: [
        const StatusBar(),
        TopBar(title: tp.tr('garage.title'), subtitle: tp.tr('garage.subtitle'), go: widget.go),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: ListView(
              children: [
                if (showProBanner)
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.orange.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.orange.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.workspace_premium, size: 18, color: AppColors.orange),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Essai gratuit — Mécanicien Pro recommandé',
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
                              ),
                              TextButton(
                                onPressed: () => widget.go('subscription'),
                                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
                                child: const Text('Voir les offres', style: TextStyle(fontSize: 9)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                if (auth.isMechanic) ...[
                  _mechanicHeader(dossier),
                  const SizedBox(height: 8),
                  ...dossier.vehicles.map((v) => _dossierCard(v, dossier)),
                  const SizedBox(height: 10),
                  const Divider(),
                  const SizedBox(height: 6),
                  Text('Garages partenaires',
                    style: TextStyle(color: AppColors.noir, fontSize: 10, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                ],
                SizedBox(
                  height: 38,
                  child: TextField(
                    onChanged: auth.isMechanic ? dossier.search : gp.search,
                    style: const TextStyle(fontSize: 11),
                    decoration: InputDecoration(
                      hintText: auth.isMechanic ? 'Rechercher client / plaque / modèle' : tp.tr('garage.search_hint'),
                      hintStyle: const TextStyle(fontSize: 10, color: AppColors.gris),
                      prefixIcon: const Icon(Icons.search, size: 16, color: AppColors.gris),
                      filled: true,
                      fillColor: AppColors.gcl,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                if (!auth.isMechanic) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _statBox('${gp.totalCount}', tp.tr('garage.count'), AppColors.bleu),
                      const SizedBox(width: 6),
                      _statBox('$certCount', tp.tr('garage.certified_title'), AppColors.vert),
                      const SizedBox(width: 6),
                      _statBox('${gp.availableCities.length}', tp.tr('garage.city_label'), AppColors.orange),
                    ],
                  ),
                ],
                const SizedBox(height: 10),
                if (!auth.isMechanic && gp.searchQuery.isEmpty) ...[
                  Text(tp.tr('garage.available_cities'),
                    style: TextStyle(color: AppColors.noir, fontSize: 10, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: gp.availableCities.map((city) {
                      final count = gp.service.filterByCity(city).length;
                      return ActionChip(
                        label: Text('$city ($count)',
                          style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600)),
                        onPressed: () => gp.search(city),
                        backgroundColor: AppColors.gcl,
                        side: BorderSide.none,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        visualDensity: VisualDensity.compact,
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),
                  Text(tp.tr('garage.certified_garages'),
                    style: TextStyle(color: AppColors.noir, fontSize: 10, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                ],
                if (!auth.isMechanic) ...garages.map((g) => _garageCard(g, gp.searchQuery.isNotEmpty, tp)),
              ],
            ),
          ),
        ),
        NavBar(active: 'garage', go: widget.go),
      ],
    );
  }

  Widget _mechanicHeader(MechanicDossierProvider dossier) {
    return Row(
      children: [
        Expanded(
          child: Text('Dossiers clients (${dossier.vehicles.length})',
            style: const TextStyle(color: AppColors.noir, fontSize: 11, fontWeight: FontWeight.w700)),
        ),
        IconButton(
          icon: const Icon(Icons.person_add, size: 18, color: AppColors.vert),
          onPressed: () => _showAddDossier(context),
        ),
      ],
    );
  }

  Future<void> _showAddDossier(BuildContext context) async {
    final name = TextEditingController();
    final make = TextEditingController();
    final model = TextEditingController();
    final plate = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nouveau dossier', style: TextStyle(fontSize: 13)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: name, decoration: const InputDecoration(labelText: 'Client')),
            TextField(controller: make, decoration: const InputDecoration(labelText: 'Marque')),
            TextField(controller: model, decoration: const InputDecoration(labelText: 'Modèle')),
            TextField(controller: plate, decoration: const InputDecoration(labelText: 'Plaque')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Créer')),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<MechanicDossierProvider>().addVehicle(
        make: make.text.trim(),
        model: model.text.trim(),
        customerName: name.text.trim(),
        plate: plate.text.trim(),
      );
    }
    name.dispose();
    make.dispose();
    model.dispose();
    plate.dispose();
  }

  Widget _dossierCard(CustomerVehicle v, MechanicDossierProvider dossier) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      child: CardWidget(
        child: ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: Text('${v.customerName.isNotEmpty ? v.customerName : "Client"} — ${v.shortName}',
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
          subtitle: Text('${v.plate} · Score ${v.healthScore}',
            style: const TextStyle(fontSize: 9, color: AppColors.gris)),
          trailing: b.AppBadge(text: '${v.healthScore}', variant: v.healthScore < 60 ? 'r' : 'g'),
          onTap: () => dossier.selectVehicle(v.id),
        ),
      ),
    );
  }

  Widget _statBox(String value, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(value,
              style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.w700)),
            Text(label,
              style: const TextStyle(color: AppColors.gris, fontSize: 8)),
          ],
        ),
      ),
    );
  }

  Widget _garageCard(Garage g, bool isSearch, TranslationProvider tp) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: CardWidget(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.bleu.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Center(
                    child: Icon(Icons.build_circle, color: AppColors.bleu, size: 22),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(g.name,
                              style: const TextStyle(color: AppColors.noir, fontSize: 11, fontWeight: FontWeight.w700)),
                          ),
                          if (g.certified)
                            b.AppBadge(text: tp.tr('garage.badge_certified'), variant: 'g'),
                        ],
                      ),
                      const SizedBox(height: 1),
                      Text('${g.address}, ${g.postalCode} ${g.city}',
                        style: const TextStyle(color: AppColors.gris, fontSize: 9)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
