import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../widgets/status_bar.dart';
import '../widgets/top_bar.dart';
import '../widgets/nav_bar.dart';
import '../widgets/card.dart';
import '../widgets/badge.dart' as b;
import '../providers/community_provider.dart';
import '../providers/vehicle_provider.dart';
import '../services/community_service.dart';
import '../providers/translation_provider.dart';

class CommunityScreen extends StatelessWidget {
  final void Function(String) go;

  const CommunityScreen({super.key, required this.go});

  @override
  Widget build(BuildContext context) {
    final cp = context.watch<CommunityProvider>();
    final vp = context.watch<VehicleProvider>();
    final tp = context.watch<TranslationProvider>();
    final active = vp.activeVehicle;

    return Column(
      children: [
        const StatusBar(),
        TopBar(title: tp.tr('community.title'), subtitle: tp.tr('community.subtitle'), go: go),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: ListView(
              children: [
                SizedBox(
                  height: 38,
                  child: TextField(
                    onChanged: cp.search,
                    style: const TextStyle(fontSize: 11),
                    decoration: InputDecoration(
                      hintText: tp.tr('community.search'),
                      hintStyle: const TextStyle(fontSize: 10, color: AppColors.gris),
                      prefixIcon: const Icon(Icons.search, size: 16, color: AppColors.gris),
                      suffixIcon: cp.searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 16),
                            onPressed: () => cp.search(''),
                          )
                        : null,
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
                const SizedBox(height: 10),
                if (active != null && cp.searchQuery.isEmpty) ...[
                  _sectionHeader(tp.tr('community.known_issues', {'vehicle': active.shortName})),
                  const SizedBox(height: 6),
                  if (!cp.hasVehicleIssues)
                    CardWidget(
                      child: Column(
                        children: [
                          const Text('📚', style: TextStyle(fontSize: 28)),
                          const SizedBox(height: 6),
                          Text(tp.tr('community.no_issues'),
                            style: TextStyle(color: AppColors.gris, fontSize: 10)),
                          const SizedBox(height: 2),
                          Text(tp.tr('community.explore'),
                            style: TextStyle(color: AppColors.gris, fontSize: 9)),
                        ],
                      ),
                    )
                  else
                    ...cp.vehicleIssues.map((issue) => _issueCard(issue, tp)),
                  const SizedBox(height: 10),
                  _sectionHeader(tp.tr('community.explore_brand')),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: cp.availableMakes.map((make) {
                      final count = cp.getByMake(make).length;
                      return ActionChip(
                        label: Text('$make ($count)',
                          style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600)),
                        onPressed: () => cp.search(make),
                        backgroundColor: AppColors.gcl,
                        side: BorderSide.none,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        visualDensity: VisualDensity.compact,
                      );
                    }).toList(),
                  ),
                ],
                if (cp.searchQuery.isNotEmpty && cp.hasResults)
                  _sectionHeader(tp.tr('community.results_for', {'query': cp.searchQuery})),
                if (cp.searchQuery.isNotEmpty && !cp.hasResults)
                  CardWidget(
                    child: Column(
                      children: [
                        const Text('🔍', style: TextStyle(fontSize: 28)),
                        const SizedBox(height: 6),
                        Text(tp.tr('community.no_results'),
                          style: TextStyle(color: AppColors.gris, fontSize: 10)),
                      ],
                    ),
                  ),
                if (cp.searchQuery.isNotEmpty)
                  ...cp.results.map((issue) => _issueCard(issue, tp)),
              ],
            ),
          ),
        ),
        NavBar(active: 'home', go: go),
      ],
    );
  }

  Widget _sectionHeader(String text) {
    return Text(text,
      style: const TextStyle(
        color: AppColors.noir, fontSize: 11, fontWeight: FontWeight.w700));
  }

  Widget _issueCard(KnownIssue issue, TranslationProvider tp) {
    final sevColor = issue.isCritical ? AppColors.rouge :
                    issue.isWarning ? AppColors.orange : AppColors.bleu;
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
                width: 6, height: 50,
                decoration: BoxDecoration(
                  color: sevColor,
                  borderRadius: BorderRadius.circular(3),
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
                          child: Text(issue.title,
                            style: const TextStyle(color: AppColors.noir, fontSize: 11, fontWeight: FontWeight.w700)),
                        ),
                        b.AppBadge(text: issue.severity == 'r' ? tp.tr('community.severity_critical') : issue.severity == 'o' ? tp.tr('community.severity_frequent') : tp.tr('community.severity_minor'),
                          variant: issue.severity),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text('${issue.make} ${issue.model} (${issue.years.first}-${issue.years.last})',
                      style: const TextStyle(color: AppColors.bleu, fontSize: 9, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(issue.description,
                      style: const TextStyle(color: AppColors.gris, fontSize: 9, height: 1.3)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.gcl,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _detailRow(tp.tr('community.symptom_label'), issue.symptom),
                const SizedBox(height: 3),
                _detailRow(tp.tr('community.cause_label'), issue.cause),
                const SizedBox(height: 3),
                _detailRow(tp.tr('community.solution_label'), issue.solution),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              _tag(tp.tr('community.frequency_label', {'pct': '${issue.frequency}'}), sevColor),
              const SizedBox(width: 6),
              _tag(tp.tr('community.cost_label', {'cost': '${issue.avgRepairCost}'}), AppColors.gris),
            ],
          ),
        ],
      ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label : ',
          style: const TextStyle(color: AppColors.noir, fontSize: 9, fontWeight: FontWeight.w600)),
        Expanded(
          child: Text(value,
            style: const TextStyle(color: AppColors.gris, fontSize: 9, height: 1.3)),
        ),
      ],
    );
  }

  Widget _tag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(text,
        style: TextStyle(color: color, fontSize: 8, fontWeight: FontWeight.w600)),
    );
  }
}
