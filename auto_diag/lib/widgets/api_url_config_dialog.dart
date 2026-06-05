import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/api_config.dart';
import '../providers/storage_provider.dart';

enum ApiUrlDialogVariant {
  /// First launch: explanatory text, single confirm button.
  firstLaunch,

  /// Settings / auth screens: cancel + save.
  edit,
}

/// Shows the API URL configuration dialog.
/// Returns the entered host/URL when confirmed, or null when cancelled.
Future<String?> showApiUrlConfigDialog(
  BuildContext context, {
  required String initialHost,
  ApiUrlDialogVariant variant = ApiUrlDialogVariant.edit,
  bool barrierDismissible = true,
}) async {
  final controller = TextEditingController(text: initialHost);
  final confirmed = await showDialog<bool>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (ctx) {
      final isFirstLaunch = variant == ApiUrlDialogVariant.firstLaunch;
      return AlertDialog(
        title: Text(
          isFirstLaunch ? 'Serveur API' : 'URL du serveur API',
          style: TextStyle(fontSize: isFirstLaunch ? 14 : 13),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isFirstLaunch) ...[
                const Text(
                  'Indiquez l\'adresse du backend sur votre réseau local (même Wi‑Fi que ce téléphone).',
                  style: TextStyle(fontSize: 11),
                ),
                const SizedBox(height: 10),
              ],
              TextField(
                controller: controller,
                decoration: InputDecoration(
                  labelText: isFirstLaunch ? 'URL du serveur' : 'Adresse (http://IP:8000)',
                  hintText: ApiConfig.suggestedHost,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: isFirstLaunch
            ? [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Continuer'),
                ),
              ]
            : [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Annuler', style: TextStyle(fontSize: 10)),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Enregistrer', style: TextStyle(fontSize: 10)),
                ),
              ],
      );
    },
  );
  final result = confirmed == true ? controller.text : null;
  controller.dispose();
  return result;
}

/// Opens the edit dialog and persists the URL via [StorageProvider].
Future<bool> promptAndSaveApiBaseUrl(
  BuildContext context, {
  bool showSnackBar = false,
}) async {
  final sp = context.read<StorageProvider>();
  final input = await showApiUrlConfigDialog(
    context,
    initialHost: sp.apiDisplayHost,
  );
  if (input == null || !context.mounted) return false;

  await sp.setApiBaseUrl(input);
  if (showSnackBar && context.mounted) {
    final host = context.read<StorageProvider>().apiDisplayHost;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('API : $host'),
        duration: const Duration(seconds: 2),
      ),
    );
  }
  return true;
}

/// Compact server config link for auth screens (login / register).
class ApiServerConfigLink extends StatelessWidget {
  const ApiServerConfigLink({super.key});

  Future<void> _testConnection(BuildContext context) async {
    final api = context.read<StorageProvider>().apiService;
    if (api == null) return;
    final result = await api.testConnection();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.message, style: const TextStyle(fontSize: 11)),
        backgroundColor: result.ok ? null : Colors.red.shade800,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final host = context.watch<StorageProvider>().apiDisplayHost;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Serveur : $host',
          style: const TextStyle(color: Colors.white38, fontSize: 9),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        TextButton(
          onPressed: () => promptAndSaveApiBaseUrl(context),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 4),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text(
            'Configurer le serveur',
            style: TextStyle(color: Colors.white54, fontSize: 10),
          ),
        ),
        TextButton(
          onPressed: () => _testConnection(context),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 2),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text(
            'Tester la connexion',
            style: TextStyle(color: Colors.white38, fontSize: 9),
          ),
        ),
      ],
    );
  }
}
