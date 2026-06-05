import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../widgets/status_bar.dart';
import '../widgets/top_bar.dart';
import '../widgets/card.dart';
import '../providers/storage_provider.dart';

class LegalScreen extends StatelessWidget {
  final void Function(String) go;

  const LegalScreen({super.key, required this.go});

  @override
  Widget build(BuildContext context) {
    final sp = context.watch<StorageProvider>();

    return Column(
      children: [
        const StatusBar(),
        TopBar(title: 'Mentions légales', subtitle: 'Diagnostic & confidentialité', go: go),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: ListView(
              children: [
                const CardWidget(
                  child: Text(
                    'AVERTISSEMENT DIAGNOSTIC\n\n'
                    'AutoDiag fournit des informations indicatives issues des codes OBD-II et des capteurs. '
                    'Ce n\'est pas un substitut à l\'avis d\'un mécanicien qualifié. '
                    'Ne conduisez pas si une alerte critique (rouge) est active.\n\n'
                    'Les niveaux de confiance affichés reflètent la qualité de la correspondance en base — '
                    'validez toujours les réparations importantes en garage.',
                    style: TextStyle(fontSize: 10, height: 1.4),
                  ),
                ),
                const SizedBox(height: 8),
                const CardWidget(
                  child: Text(
                    'PRÉDICTIONS IA\n\n'
                    'Les alertes prédictives (2–4 semaines) sont basées sur l\'analyse statistique de vos données capteurs. '
                    'Précision cible > 78 % en phase mature. '
                    'Disclaimer : « Prédiction basée sur les données — consultez un mécanicien ».',
                    style: TextStyle(fontSize: 10, height: 1.4),
                  ),
                ),
                const SizedBox(height: 8),
                CardWidget(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Confidentialité & chiffrement',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 6),
                      const Text(
                        'Les données véhicule sont stockées localement (Hive/SQLite) et synchronisées '
                        'uniquement si vous activez la synchro cloud. Transmission chiffrée TLS vers le serveur. '
                        'Aucune vente de données à des tiers.',
                        style: TextStyle(fontSize: 10, height: 1.4, color: AppColors.gris),
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        title: const Text('Opt-in synchronisation cloud', style: TextStyle(fontSize: 10)),
                        value: sp.cloudSyncOptIn,
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        onChanged: (v) => sp.setCloudSyncOptIn(v),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
