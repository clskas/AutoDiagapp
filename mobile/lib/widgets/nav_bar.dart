import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/translation_provider.dart';
import '../providers/auth_provider.dart';
import '../utils/role_access.dart';

class NavBar extends StatelessWidget {
  final String active;
  final void Function(String) go;

  const NavBar({super.key, required this.active, required this.go});

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<TranslationProvider>();
    final auth = context.watch<AuthProvider>();
    final items = RoleAccess.navItems(auth.user);

    return Container(
      color: AppColors.blanc,
      child: Row(
        children: items.map((it) {
          final isActive = active == it.id;
          return Expanded(
            child: GestureDetector(
              onTap: () => go(it.id),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(it.icon, style: const TextStyle(fontSize: 14)),
                    const SizedBox(height: 1),
                    Text(
                      tp.tr(it.labelKey),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                        color: isActive ? AppColors.vert : const Color(0xFFAAAAAA),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
