import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/translation_provider.dart';
import '../providers/auth_provider.dart';
import '../utils/role_access.dart';
import 'badge.dart' as b;

class TopBar extends StatelessWidget {
  final String? title;
  final String? subtitle;
  final void Function(String)? go;

  const TopBar({super.key, this.title, this.subtitle, this.go});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Container(
      color: AppColors.vert,
      padding: const EdgeInsets.fromLTRB(14, 9, 14, 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 26, height: 26,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: const Center(child: Text('🔧', style: TextStyle(fontSize: 14))),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.watch<TranslationProvider>().tr('app.title'),
                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
                  if (subtitle != null)
                    Text(subtitle!,
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.65), fontSize: 9)),
                ],
              ),
              const Spacer(),
              if (auth.isLoggedIn)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: b.AppBadge(
                    text: RoleAccess.roleBadgeShort(auth.user),
                    variant: RoleAccess.roleBadgeVariant(auth.user),
                  ),
                ),
              GestureDetector(
                onTap: go != null ? () => go!('settings') : null,
                child: const Text('☰',
                  style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ],
          ),
          if (title != null)
            Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text(title!,
                style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 11, fontWeight: FontWeight.w600)),
            ),
        ],
      ),
    );
  }
}
