import '../models/user.dart';

/// Role-based navigation and screen access for AutoDiag.
class RoleAccess {
  RoleAccess._();

  static String effectiveRole(AppUser? user) => user?.role ?? 'driver';

  static bool isMechanic(AppUser? user) => user?.isMechanic ?? false;

  static bool isFleetManager(AppUser? user) => user?.isFleetManager ?? false;

  static bool isDriver(AppUser? user) =>
      user == null || user.isDriver || (!user.isMechanic && !user.isFleetManager);

  /// Bottom-nav tabs visible for the current role.
  static List<({String id, String icon, String labelKey})> navItems(AppUser? user) {
    final items = <({String id, String icon, String labelKey})>[
      (id: 'home', icon: '🏠', labelKey: 'nav.home'),
      (id: 'live', icon: '📡', labelKey: 'nav.live'),
      (id: 'dtc', icon: '⚠️', labelKey: 'nav.dtc'),
      (id: 'health', icon: '💚', labelKey: 'nav.health'),
    ];
    if (isMechanic(user)) {
      items.add((id: 'garage', icon: '🔧', labelKey: 'nav.garage'));
    }
    if (isFleetManager(user)) {
      items.add((id: 'fleet', icon: '🚛', labelKey: 'nav.fleet'));
    }
    return items;
  }

  /// Whether [screen] may be opened for [user] (null = guest / demo).
  static bool canAccessScreen(AppUser? user, String screen) {
    switch (screen) {
      case 'fleet':
      case 'vehicle':
        return isFleetManager(user);
      case 'elm327':
      case 'community':
        return isMechanic(user);
      default:
        return true;
    }
  }

  /// French display label for settings / top bar.
  static String roleLabelFr(AppUser? user) {
    if (user == null) return 'Invité';
    switch (user.role) {
      case 'mechanic':
        return 'Mécanicien Pro';
      case 'fleet':
        return 'Gestionnaire flotte';
      case 'admin':
        return 'Administrateur';
      default:
        return 'Conducteur';
    }
  }

  /// Short badge text for compact UI.
  static String roleBadgeShort(AppUser? user) {
    if (user == null) return 'Invité';
    switch (user.role) {
      case 'mechanic':
        return 'Pro';
      case 'fleet':
        return 'Flotte';
      case 'admin':
        return 'Admin';
      default:
        return 'Conducteur';
    }
  }

  /// Badge color variant key for [AppBadge].
  static String roleBadgeVariant(AppUser? user) {
    if (user == null) return 'g';
    switch (user.role) {
      case 'mechanic':
        return 'b';
      case 'fleet':
        return 'o';
      case 'admin':
        return 'b';
      default:
        return 'g';
    }
  }

  /// Default landing tab after connect for each role.
  static String homeScreenFor(AppUser? user) => 'home';
}
