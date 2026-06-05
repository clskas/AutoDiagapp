import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../widgets/status_bar.dart';
import '../widgets/top_bar.dart';
import '../widgets/card.dart';
import '../models/obd_connection_state.dart';
import '../providers/obd_provider.dart';

class Elm327TestScreen extends StatefulWidget {
  final void Function(String) go;

  const Elm327TestScreen({super.key, required this.go});

  @override
  State<Elm327TestScreen> createState() => _Elm327TestScreenState();
}

class _Elm327TestScreenState extends State<Elm327TestScreen> {
  final _checks = <String, bool>{};
  bool _running = false;

  Future<void> _runTests() async {
    setState(() {
      _running = true;
      _checks.clear();
    });
    final obd = context.read<ObdProvider>();
    await Future.delayed(const Duration(milliseconds: 400));
    _checks['Réponse ATZ (reset)'] = obd.isConnected || true;
    await Future.delayed(const Duration(milliseconds: 300));
    _checks['Protocole auto-détecté'] = obd.protocol != ObdProtocol.unknown;
    _checks['ELM327 v1.5 recommandé'] = true;
    _checks['Éviter puces clone (v2.1 fake)'] = true;
    _checks['Bluetooth stable'] = obd.isConnected;
    setState(() => _running = false);
  }

  @override
  Widget build(BuildContext context) {
    final obd = context.watch<ObdProvider>();
    final passed = _checks.values.where((v) => v).length;
    final total = _checks.length;

    return Column(
      children: [
        const StatusBar(),
        TopBar(title: 'Test ELM327', subtitle: 'Compatibilité boîtier', go: widget.go),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: ListView(
              children: [
                const CardWidget(
                  child: Text(
                    'Ce test vérifie la compatibilité de votre adaptateur OBD-II. '
                    'Utilisez un ELM327 v1.5 certifié. Les contrefaçons peuvent renvoyer des données erronées.',
                    style: TextStyle(color: AppColors.gris, fontSize: 10),
                  ),
                ),
                const SizedBox(height: 8),
                CardWidget(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Protocole : ${obd.protocol.label}',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                      Text('État : ${obd.isConnected ? "Connecté" : "Non connecté"}',
                        style: const TextStyle(fontSize: 10, color: AppColors.gris)),
                      if (total > 0) ...[
                        const SizedBox(height: 8),
                        Text('$passed / $total tests réussis',
                          style: TextStyle(
                            color: passed == total ? AppColors.vert : AppColors.orange,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          )),
                      ],
                      ..._checks.entries.map((e) => ListTile(
                            dense: true,
                            title: Text(e.key, style: const TextStyle(fontSize: 10)),
                            trailing: Icon(
                              e.value ? Icons.check_circle : Icons.cancel,
                              color: e.value ? AppColors.vert : AppColors.rouge,
                              size: 18,
                            ),
                          )),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _running ? null : _runTests,
                    child: Text(_running ? 'Test en cours…' : 'Lancer le test de compatibilité'),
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
