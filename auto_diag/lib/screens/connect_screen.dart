import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../widgets/status_bar.dart';
import '../widgets/card.dart';
import '../models/obd_connection_state.dart';
import '../providers/obd_provider.dart';
import '../services/obd_service.dart';

class ConnectScreen extends StatefulWidget {
  final void Function(String) go;

  const ConnectScreen({super.key, required this.go});

  @override
  State<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends State<ConnectScreen> {
  final _devices = [
    {'name': 'OBDII ELM327 v1.5', 'address': '00:1A:3F:12:34:56', 'rssi': -58},
    {'name': 'CAR_SCANNER', 'address': '00:1A:3F:AB:CD:EF', 'rssi': -72},
    {'name': 'BT_OBD', 'address': '00:1A:3F:98:76:54', 'rssi': -85},
  ];

  String? _selectedAddress;
  bool _scanning = false;

  @override
  void initState() {
    super.initState();
    _startScan();
  }

  void _startScan() {
    setState(() => _scanning = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _scanning = false);
    });
  }

  Future<void> _connect() async {
    if (_selectedAddress == null) return;
    final obd = context.read<ObdProvider>();
    await obd.connect(_selectedAddress!);
  }

  Future<void> _connectDemo() async {
    final obd = context.read<ObdProvider>();
    setState(() => _selectedAddress = kSimulatorDeviceAddress);
    await obd.connectSimulator();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final obd = context.watch<ObdProvider>();
    if (obd.connectionState == ObdConnectionState.connected) {
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.go('home'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final obd = context.watch<ObdProvider>();
    final showBtUi = !obd.isConnected && !obd.isConnecting;

    return Column(
      children: [
        const StatusBar(),
        Container(
          color: AppColors.gcl,
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('CONNEXION OBD-II',
                style: TextStyle(color: AppColors.gris, fontSize: 9, fontWeight: FontWeight.w600)),
              SizedBox(height: 2),
              Text('Boîtier ELM327 Bluetooth ou mode démo',
                style: TextStyle(color: AppColors.noir, fontSize: 13, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                _buildConnectionStatus(obd),
                const SizedBox(height: 12),
                if (!showBtUi)
                  _buildProgressSteps(obd)
                else ...[
                  _buildDemoButton(obd),
                  const SizedBox(height: 14),
                  _buildDeviceList(),
                  const SizedBox(height: 12),
                  _buildConnectButton(obd),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDemoButton(ObdProvider obd) {
    final busy = obd.isConnecting;
    return CardWidget(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.bleu.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.science_outlined, color: AppColors.bleu, size: 22),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Mode démo / Simulateur',
                      style: TextStyle(
                        color: AppColors.noir,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      )),
                    SizedBox(height: 2),
                    Text('Sans boîtier ELM327 — données fictives pour tester l\'app',
                      style: TextStyle(color: AppColors.gris, fontSize: 9)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: busy ? null : _connectDemo,
              icon: const Icon(Icons.play_circle_outline, size: 18),
              label: Text(
                busy ? 'Connexion…' : 'Lancer le simulateur',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.bleu,
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFFCCCCCC),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectionStatus(ObdProvider obd) {
    String title, subtitle;
    Color color;
    IconData icon;
    switch (obd.connectionState) {
      case ObdConnectionState.scanning:
        title = 'Recherche du boîtier…';
        subtitle = obd.isSimulatorMode
            ? 'Démarrage du simulateur…'
            : 'Scan Bluetooth en cours…';
        color = AppColors.vert;
        icon = Icons.bluetooth_searching;
      case ObdConnectionState.connecting:
        title = 'Connexion en cours…';
        subtitle = obd.isSimulatorMode
            ? 'Chargement des données simulées…'
            : 'Établissement de la liaison…';
        color = AppColors.orange;
        icon = obd.isSimulatorMode ? Icons.science_outlined : Icons.bluetooth_connected;
      case ObdConnectionState.connected:
        title = '✅ Connecté !';
        subtitle = obd.isSimulatorMode
            ? 'Mode démo — Toyota Corolla 2012 (simulé)'
            : 'Toyota Corolla 2012 · 143 000 km';
        color = AppColors.vert;
        icon = Icons.check_circle;
      case ObdConnectionState.error:
        title = 'Erreur de connexion';
        subtitle = obd.errorMessage ?? 'Vérifiez le boîtier OBD-II';
        color = AppColors.rouge;
        icon = Icons.error;
      default:
        title = 'En attente…';
        subtitle = 'Choisissez le mode démo ou un boîtier Bluetooth';
        color = AppColors.gris;
        icon = Icons.bluetooth_disabled;
    }

    return CardWidget(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          Icon(icon, size: 36, color: color),
          const SizedBox(height: 8),
          Text(title,
            style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
          const SizedBox(height: 3),
          Text(subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.gris, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildProgressSteps(ObdProvider obd) {
    final isDemo = obd.isSimulatorMode;
    final steps = isDemo
        ? [
            'Simulateur activé',
            'Données capteurs générées',
            'Codes DTC de démonstration',
            'Prêt à diagnostiquer !',
          ]
        : [
            'Bluetooth activé',
            'Boîtier ELM327 détecté',
            'Protocole ${obd.protocol.label} identifié',
            'Véhicule connecté !',
          ];

    final currentStep = obd.isConnected ? 4 : obd.isConnecting ? 2 : 1;

    return Column(
      children: List.generate(steps.length, (i) {
        final done = i < currentStep;
        return Container(
          margin: const EdgeInsets.only(bottom: 5),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: done ? AppColors.vertL : AppColors.gcl,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: done ? AppColors.vert : const Color(0xFFEEEEEE)),
          ),
          child: Row(
            children: [
              Text(done ? '✅' : ['📡', '🔍', '🔗', '✅'][i], style: const TextStyle(fontSize: 14)),
              const SizedBox(width: 9),
              Text(steps[i],
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: done ? FontWeight.w600 : FontWeight.w400,
                  color: done ? AppColors.vert : AppColors.gris)),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildDeviceList() {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('BOÎTIERS BLUETOOTH',
                style: TextStyle(color: AppColors.vert, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 1)),
              GestureDetector(
                onTap: _startScan,
                child: Row(
                  children: [
                    Icon(Icons.refresh, size: 14, color: _scanning ? AppColors.gris : AppColors.vert),
                    const SizedBox(width: 3),
                    Text(_scanning ? 'Scan…' : 'Actualiser',
                      style: TextStyle(
                        fontSize: 9,
                        color: _scanning ? AppColors.gris : AppColors.vert,
                        fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text('Nécessite un boîtier ELM327 appairé',
            style: TextStyle(color: AppColors.gris, fontSize: 8)),
          const SizedBox(height: 8),
          Expanded(
            child: _scanning
              ? const Center(child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(width: 32, height: 32, child: CircularProgressIndicator(strokeWidth: 2)),
                    SizedBox(height: 8),
                    Text('Recherche d\'appareils…',
                      style: TextStyle(color: AppColors.gris, fontSize: 10)),
                  ],
                ))
              : ListView.builder(
                  itemCount: _devices.length,
                  itemBuilder: (ctx, i) {
                    final d = _devices[i];
                    final selected = _selectedAddress == d['address'];
                    return GestureDetector(
                      onTap: () => setState(() => _selectedAddress = d['address'] as String),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: selected ? AppColors.vertL : AppColors.blanc,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: selected ? AppColors.vert : const Color(0xFFEEEEEE),
                            width: selected ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36, height: 36,
                              decoration: BoxDecoration(
                                color: selected ? AppColors.vert.withValues(alpha: 0.15) : AppColors.gcl,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Icon(Icons.bluetooth, size: 20,
                                  color: selected ? AppColors.vert : AppColors.gris),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(d['name'] as String,
                                    style: TextStyle(
                                      color: AppColors.noir,
                                      fontSize: 11,
                                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500)),
                                  Text(d['address'] as String,
                                    style: const TextStyle(color: AppColors.gris, fontSize: 9)),
                                ],
                              ),
                            ),
                            Text('${d['rssi']} dBm',
                              style: const TextStyle(color: AppColors.gris, fontSize: 9)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectButton(ObdProvider obd) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _selectedAddress != null && _selectedAddress != kSimulatorDeviceAddress
            ? _connect
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.vert,
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFCCCCCC),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          padding: const EdgeInsets.symmetric(vertical: 11),
        ),
        child: const Text('🔌 Connecter via Bluetooth', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
      ),
    );
  }
}
