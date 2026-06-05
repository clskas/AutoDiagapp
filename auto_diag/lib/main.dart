import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'services/obd_service.dart';
import 'services/obd_elm327_service.dart';
import 'services/switchable_obd_service.dart';
import 'services/storage_service.dart';
import 'services/pdf_service.dart';
import 'providers/obd_provider.dart';
import 'providers/vehicle_provider.dart';
import 'providers/dtc_provider.dart';
import 'providers/maintenance_provider.dart';
import 'providers/predictive_provider.dart';
import 'providers/community_provider.dart';
import 'providers/garage_provider.dart';
import 'providers/storage_provider.dart';
import 'providers/translation_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/mechanic_dossier_provider.dart';
import 'providers/fleet_alert_provider.dart';
import 'providers/subscription_provider.dart';
import 'screens/brand_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/connect_screen.dart';
import 'screens/home_screen.dart';
import 'screens/live_screen.dart';
import 'screens/dtc_screen.dart';
import 'screens/health_screen.dart';
import 'screens/fleet_screen.dart';
import 'screens/vehicle_screen.dart';
import 'screens/maintenance_screen.dart';
import 'screens/predictive_screen.dart';
import 'screens/community_screen.dart';
import 'screens/garage_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/elm327_test_screen.dart';
import 'screens/subscription_screen.dart';
import 'screens/legal_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'services/dtc_lookup_service.dart';
import 'services/coolant_alert_service.dart';
import 'services/session_recording_service.dart';
import 'services/api_service.dart';
import 'services/sync_service.dart';
import 'services/fcm_service.dart';
import 'services/auth_service.dart';
import 'services/mechanic_dossier_service.dart';
import 'services/vehicle_profile_service.dart';
import 'widgets/coolant_alert_overlay.dart';
import 'config/api_config.dart';
import 'widgets/api_url_config_dialog.dart';
import 'utils/role_access.dart';

ObdService _createObdService() {
  try {
    // Android defaults to ELM327; demo mode swaps to MockObdService at runtime.
    if (Platform.isAndroid) {
      return SwitchableObdService(ObdElm327Service());
    }
  } catch (_) {}
  return MockObdService();
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // Desktop/web/tests sans google-services.json
  }
  final storage = StorageService();
  await storage.init();
  await DtcLookupService.instance.load();
  final sessionRecording = SessionRecordingService();
  await sessionRecording.init();
  final vehicleProfile = VehicleProfileService();
  await vehicleProfile.init();
  final savedApiUrl = storage.getString(ApiConfig.storageKey);
  final api = ApiService(baseUrl: savedApiUrl);
  final sync = SyncService(api);
  await sync.init();
  FcmService.instance.bindApi(api);
  await FcmService.instance.init();
  final mechanicDossier = MechanicDossierService(api, sync);
  await mechanicDossier.init();
  final maintenanceProvider = MaintenanceProvider();
  await maintenanceProvider.init(storage.activeVehicle?.mileage ?? 0);
  final obdService = _createObdService();
  runApp(AutoDiagApp(
    storage: storage,
    obdService: obdService,
    maintenanceProvider: maintenanceProvider,
    sessionRecording: sessionRecording,
    vehicleProfile: vehicleProfile,
    syncService: sync,
    apiService: api,
    mechanicDossier: mechanicDossier,
  ));
}

class AutoDiagApp extends StatelessWidget {
  final StorageService storage;
  final ObdService obdService;
  final MaintenanceProvider maintenanceProvider;
  final SessionRecordingService sessionRecording;
  final VehicleProfileService vehicleProfile;
  final SyncService syncService;
  final ApiService apiService;
  final MechanicDossierService mechanicDossier;

  const AutoDiagApp({
    super.key,
    required this.storage,
    required this.obdService,
    required this.maintenanceProvider,
    required this.sessionRecording,
    required this.vehicleProfile,
    required this.syncService,
    required this.apiService,
    required this.mechanicDossier,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider.value(value: sessionRecording),
        Provider.value(value: vehicleProfile),
        Provider.value(value: syncService),
        Provider.value(value: apiService),
        Provider.value(value: mechanicDossier),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(AuthService(apiService, storage), syncService),
        ),
        ChangeNotifierProvider(
          create: (ctx) => MechanicDossierProvider(ctx.read<MechanicDossierService>()),
        ),
        ChangeNotifierProvider(
          create: (ctx) => SubscriptionProvider(ctx.read<ApiService>()),
        ),
        ChangeNotifierProvider(
          create: (ctx) => FleetAlertProvider(ctx.read<ApiService>()),
        ),
        ChangeNotifierProvider(create: (_) => CoolantAlertService()),
        ChangeNotifierProvider(create: (ctx) {
          final obd = ObdProvider(obdService);
          obd.bindServices(
            coolant: ctx.read<CoolantAlertService>(),
            sessions: ctx.read<SessionRecordingService>(),
            profiles: ctx.read<VehicleProfileService>(),
          );
          return obd;
        }),
        ChangeNotifierProvider(
          create: (ctx) => VehicleProvider(storage, ctx.read<VehicleProfileService>()),
        ),
        ChangeNotifierProvider(create: (_) => DtcProvider(obdService, storage)),
        ChangeNotifierProvider.value(value: maintenanceProvider),
        Provider.value(value: PdfService()),
        ChangeNotifierProvider(create: (ctx) {
          final pred = PredictiveProvider();
          final obd = ctx.read<ObdProvider>();
          pred.init(obd);
          return pred;
        }),
        ChangeNotifierProvider(create: (ctx) {
          final cp = CommunityProvider();
          final vp = ctx.read<VehicleProvider>();
          cp.init(vp);
          return cp;
        }),
        ChangeNotifierProvider(create: (_) => GarageProvider()),
        ChangeNotifierProvider(create: (ctx) => StorageProvider(storage, ctx.read<ApiService>())),
        ChangeNotifierProvider(create: (_) => TranslationProvider(storage.getString('locale'))),
      ],
      child: MaterialApp(
        title: 'AutoDiag',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const CoolantAlertOverlay(child: AutoDiagShell()),
      ),
    );
  }
}

class AutoDiagShell extends StatefulWidget {
  const AutoDiagShell({super.key});

  @override
  State<AutoDiagShell> createState() => _AutoDiagShellState();
}

class _AutoDiagShellState extends State<AutoDiagShell> {
  String _screen = 'splash';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initAuth());
  }

  Future<void> _initAuth() async {
    final auth = context.read<AuthProvider>();
    final coolant = context.read<CoolantAlertService>();
    final profiles = context.read<VehicleProfileService>();
    final vehicle = context.read<VehicleProvider>();
    await auth.init();
    coolant.bindProfileService(profiles, vehicleId: vehicle.activeVehicle?.id);
    if (mounted) await _maybeShowApiUrlDialog();
  }

  Future<void> _maybeShowApiUrlDialog() async {
    if (!Platform.isAndroid && !Platform.isIOS) return;
    final sp = context.read<StorageProvider>();
    if (sp.apiUrlPromptShown) return;
    await sp.markApiUrlPromptShown();
    if (!mounted) return;
    final input = await showApiUrlConfigDialog(
      context,
      initialHost: sp.apiDisplayHost,
      variant: ApiUrlDialogVariant.firstLaunch,
      barrierDismissible: false,
    );
    if (input != null && mounted) {
      await sp.setApiBaseUrl(input);
    }
  }

  void _go(String screen) {
    final auth = context.read<AuthProvider>();
    if (!RoleAccess.canAccessScreen(auth.user, screen)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Accès non autorisé pour votre profil.'),
            duration: Duration(seconds: 3),
          ),
        );
      }
      setState(() => _screen = 'home');
      return;
    }
    setState(() => _screen = screen);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: _buildScreen());
  }

  Widget _buildScreen() {
    switch (_screen) {
      case 'brand':    return const BrandScreen();
      case 'splash':   return SplashScreen(go: _go);
      case 'login':    return LoginScreen(go: _go);
      case 'register': return RegisterScreen(go: _go);
      case 'connect':  return ConnectScreen(go: _go);
      case 'vehicle':     return VehicleScreen(go: _go);
      case 'maintenance': return MaintenanceScreen(go: _go);
      case 'home':        return HomeScreen(go: _go);
      case 'live':     return LiveScreen(go: _go);
      case 'dtc':      return DtcScreen(go: _go);
      case 'health':   return HealthScreen(go: _go);
      case 'settings':  return SettingsScreen(go: _go);
      case 'subscription': return SubscriptionScreen(go: _go);
      case 'predictive': return PredictiveScreen(go: _go);
      case 'community': return CommunityScreen(go: _go);
      case 'garage':   return GarageScreen(go: _go);
      case 'fleet':    return FleetScreen(go: _go);
      case 'elm327':   return Elm327TestScreen(go: _go);
      case 'legal':    return LegalScreen(go: _go);
      default:         return SplashScreen(go: _go);
    }
  }
}
