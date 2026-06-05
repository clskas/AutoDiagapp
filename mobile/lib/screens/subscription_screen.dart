import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../widgets/status_bar.dart';
import '../widgets/top_bar.dart';
import '../widgets/nav_bar.dart';
import '../widgets/card.dart';
import '../providers/subscription_provider.dart';
import '../models/subscription.dart';

class SubscriptionScreen extends StatefulWidget {
  final void Function(String) go;

  const SubscriptionScreen({super.key, required this.go});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SubscriptionProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final sub = context.watch<SubscriptionProvider>();

    return Column(
      children: [
        const StatusBar(),
        TopBar(title: 'Abonnement', subtitle: 'Choisissez votre offre', go: widget.go),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: sub.loading && sub.plans.isEmpty
                ? const Center(child: CircularProgressIndicator(color: AppColors.vert))
                : ListView(
                    children: [
                      CardWidget(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Votre abonnement actuel',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              sub.current.planName,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.vert),
                            ),
                            if (sub.current.expiresAt != null)
                              Text(
                                'Expire le ${_formatDate(sub.current.expiresAt!)}',
                                style: const TextStyle(fontSize: 9, color: AppColors.gris),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...sub.plans.map((p) => _planCard(p, sub)),
                      const SizedBox(height: 8),
                      const Text(
                        'Mode développement : l\'achat simule une activation 30 jours via l\'API.',
                        style: TextStyle(fontSize: 8, color: AppColors.gris),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
          ),
        ),
        NavBar(active: 'home', go: widget.go),
      ],
    );
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Widget _planCard(SubscriptionPlan plan, SubscriptionProvider sub) {
    final isCurrent = sub.current.planId == plan.id;
    final price = plan.priceEur <= 0 ? 'Gratuit' : '${plan.priceEur.toStringAsFixed(2)} €/mois';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: CardWidget(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    plan.nameFr,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                  ),
                ),
                Text(price, style: const TextStyle(fontSize: 10, color: AppColors.vert, fontWeight: FontWeight.w600)),
              ],
            ),
            if (plan.features.isNotEmpty) ...[
              const SizedBox(height: 6),
              ...plan.features.take(4).map(
                    (f) => Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text('• $f', style: const TextStyle(fontSize: 9, color: AppColors.gris)),
                    ),
                  ),
            ],
            const SizedBox(height: 8),
            if (isCurrent)
              const Text('Plan actif', style: TextStyle(fontSize: 9, color: AppColors.vert, fontWeight: FontWeight.w600))
            else if (plan.id != 'free')
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: sub.loading ? null : () => _subscribe(plan.id, sub),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.vert,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  child: const Text('S\'abonner', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _subscribe(String planId, SubscriptionProvider sub) async {
    final ok = await sub.subscribe(planId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? 'Abonnement activé avec succès !' : 'Impossible d\'activer l\'abonnement.'),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
