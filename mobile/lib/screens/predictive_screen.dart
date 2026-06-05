import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../widgets/status_bar.dart';
import '../widgets/top_bar.dart';
import '../widgets/nav_bar.dart';
import '../widgets/card.dart';
import '../widgets/section_label.dart';
import '../widgets/score_ring.dart';
import '../widgets/badge.dart' as b;
import '../providers/predictive_provider.dart';
import '../providers/obd_provider.dart';
import '../services/predictive_service.dart';
import '../providers/translation_provider.dart';

class PredictiveScreen extends StatelessWidget {
  final void Function(String) go;

  const PredictiveScreen({super.key, required this.go});

  @override
  Widget build(BuildContext context) {
    final pred = context.watch<PredictiveProvider>();
    final obd = context.watch<ObdProvider>();
    final tp = context.watch<TranslationProvider>();

    final critical = pred.criticalPredictions;
    final warnings = pred.warningPredictions;
    final info = pred.infoPredictions;

    return Column(
      children: [
        const StatusBar(),
        TopBar(title: tp.tr('predictive.title'), subtitle: tp.tr('predictive.subtitle'), go: go),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: ListView(
              children: [
                const CardWidget(
                  child: Text(
                    'Prédiction basée sur les données — consultez un mécanicien. '
                    'Modèle cible : séries capteurs 30+ jours.',
                    style: TextStyle(fontSize: 9, color: AppColors.gris, height: 1.3),
                  ),
                ),
                const SizedBox(height: 8),
                CardWidget(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      ScoreRing(value: pred.predictiveScore),
                      const SizedBox(height: 6),
                      RichText(
                        text: TextSpan(
                          style: const TextStyle(color: AppColors.gris, fontSize: 11),
                          children: [
                            TextSpan(
                              text: pred.predictiveScore > 75 ? tp.tr('predictive.low_risk') :
                                   pred.predictiveScore > 50 ? tp.tr('predictive.moderate_risk') : tp.tr('predictive.high_risk'),
                              style: TextStyle(
                                color: pred.predictiveScore > 75 ? AppColors.vert :
                                       pred.predictiveScore > 50 ? AppColors.orange : AppColors.rouge,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            TextSpan(text: ' · ${tp.tr('predictive.days', {'days': '${pred.daysToNextFailure}'})}'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(tp.tr('predictive.anomalies', {'count': '${pred.totalCount}'}),
                        style: TextStyle(
                          fontSize: 9,
                          color: pred.totalCount > 0 ? AppColors.orange : AppColors.vert,
                          fontWeight: FontWeight.w600,
                        )),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _statBox(tp.tr('predictive.ia_score'), '${pred.predictiveScore}', pred.predictiveScore > 75 ? AppColors.vert : pred.predictiveScore > 50 ? AppColors.orange : AppColors.rouge),
                    const SizedBox(width: 8),
                    _statBox(tp.tr('predictive.critical_label'), '${critical.length}', AppColors.rouge),
                    const SizedBox(width: 8),
                    _statBox(tp.tr('predictive.warning_label'), '${warnings.length}', AppColors.orange),
                    const SizedBox(width: 8),
                    _statBox(tp.tr('predictive.info_label'), '${info.length}', AppColors.bleu),
                  ],
                ),
                const SizedBox(height: 8),
                if (!obd.liveDataActive)
                  CardWidget(
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, color: AppColors.bleu, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(tp.tr('predictive.activate'),
                            style: TextStyle(color: AppColors.gris, fontSize: 10)),
                        ),
                      ],
                    ),
                  ),
                if (critical.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  CardWidget(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionLabel(text: tp.tr('predictive.critical')),
                        ...critical.map((f) => _failureItem(f, true, tp)),
                      ],
                    ),
                  ),
                ],
                if (warnings.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  CardWidget(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionLabel(text: tp.tr('predictive.warning')),
                        ...warnings.map((f) => _failureItem(f, false, tp)),
                      ],
                    ),
                  ),
                ],
                if (info.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  CardWidget(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionLabel(text: tp.tr('predictive.info')),
                        ...info.map((f) => _failureItem(f, false, tp)),
                      ],
                    ),
                  ),
                ],
                if (pred.totalCount == 0 && obd.liveDataActive)
                  CardWidget(
                    child: Column(
                      children: [
                        const Text('✅', style: TextStyle(fontSize: 36)),
                        const SizedBox(height: 8),
                        Text(tp.tr('predictive.no_anomalies'),
                          style: TextStyle(color: AppColors.vert, fontSize: 13, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text(tp.tr('predictive.all_normal'),
                          style: TextStyle(color: AppColors.gris, fontSize: 10)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        NavBar(active: 'health', go: go),
      ],
    );
  }

  Widget _statBox(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.blanc,
          border: Border.all(color: const Color(0xFFEEEEEE)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(value,
              style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.w700)),
            Text(label,
              style: const TextStyle(color: AppColors.gris, fontSize: 8)),
          ],
        ),
      ),
    );
  }

  Widget _failureItem(PredictiveFailure f, bool isLast, TranslationProvider tp) {
    final sevColor = f.severity == 'r' ? AppColors.rouge :
                    f.severity == 'o' ? AppColors.orange : AppColors.bleu;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: isLast ? null : const Border(bottom: BorderSide(color: Color(0xFFF0F0F0), width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32, height: 32,
                decoration: BoxDecoration(
                  color: sevColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(child: Text(f.icon, style: const TextStyle(fontSize: 16))),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(f.title,
                            style: const TextStyle(color: AppColors.noir, fontSize: 11, fontWeight: FontWeight.w600)),
                        ),
                        b.AppBadge(
                          text: '${(f.probability * 100).round()}%',
                          variant: f.severity,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(f.description,
                      style: const TextStyle(color: AppColors.gris, fontSize: 9, height: 1.3)),
                    const SizedBox(height: 2),
                    Text(tp.tr('predictive.estimated_label', {'days': '${f.estimatedDays}'}),
                      style: TextStyle(color: sevColor, fontSize: 9, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(tp.tr('predictive.recommendation', {'rec': f.recommendation}),
                      style: const TextStyle(color: AppColors.bleu, fontSize: 8)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
