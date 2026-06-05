import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../widgets/status_bar.dart';
import '../widgets/top_bar.dart';
import '../widgets/nav_bar.dart';
import '../widgets/badge.dart' as b;
import '../widgets/card.dart';
import '../widgets/section_label.dart';
import '../providers/dtc_provider.dart';
import '../providers/vehicle_provider.dart';
import '../models/dtc_code.dart';
import '../services/storage_service.dart';
import '../services/pdf_service.dart';
import '../providers/translation_provider.dart';

class DtcScreen extends StatefulWidget {
  final void Function(String) go;

  const DtcScreen({super.key, required this.go});

  @override
  State<DtcScreen> createState() => _DtcScreenState();
}

class _DtcScreenState extends State<DtcScreen> {
  bool _showCleared = false;

  @override
  Widget build(BuildContext context) {
    final dtc = context.watch<DtcProvider>();
    final tp = context.watch<TranslationProvider>();

    final subtitle = _showCleared
      ? '0 ${tp.tr('dtc.active')}'
      : '${dtc.activeCount} ${tp.tr('dtc.active')}${dtc.pendingCount > 0 ? ' · ${dtc.pendingCount} ${tp.tr('dtc.pending')}' : ''}';

    return Column(
      children: [
        const StatusBar(),
        TopBar(title: tp.tr('dtc.title'), subtitle: subtitle, go: widget.go),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: _showCleared ? _buildCleared(tp) : _buildCodes(dtc, tp),
          ),
        ),
        NavBar(active: 'dtc', go: widget.go),
      ],
    );
  }

  Widget _buildCodes(DtcProvider dtc, TranslationProvider tp) {
    if (dtc.codes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('✅', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 14),
            Text(tp.tr('dtc.no_codes'),
              style: TextStyle(color: AppColors.vert, fontSize: 14, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(tp.tr('dtc.all_clear'),
              style: TextStyle(color: AppColors.gris, fontSize: 11)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {}, // Refresh
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.vert,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              ),
              child: Text(tp.tr('dtc.refresh'), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      );
    }

    return ListView(
      children: [
        if (dtc.hasCriticalCodes)
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFFCEBEB),
              border: Border.all(color: AppColors.rouge),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Text('🚨', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tp.tr('dtc.attention'),
                      style: const TextStyle(color: AppColors.rouge, fontSize: 11, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(tp.tr('dtc.attention_desc'),
                      style: const TextStyle(color: AppColors.gris, fontSize: 10)),
                  ],
                ),
              ],
            ),
          ),
        if (dtc.activeCodes.isNotEmpty) ...[
          CardWidget(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionLabel(text: tp.tr('dtc.active_section')),
                ...dtc.activeCodes.asMap().entries.map((e) =>
                   _dtcCodeItem(e.value, e.key == dtc.activeCodes.length - 1 && dtc.pendingCodes.isEmpty, tp)),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (dtc.pendingCodes.isNotEmpty) ...[
          CardWidget(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionLabel(text: tp.tr('dtc.pending_section')),
                ...dtc.pendingCodes.asMap().entries.map((e) =>
                   _dtcCodeItem(e.value, e.key == dtc.pendingCodes.length - 1, tp)),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () async {
              final dtcProvider = context.read<DtcProvider>();
              final vp = context.read<VehicleProvider>();
              final pdf = context.read<PdfService>();
              if (vp.activeVehicle == null) return;
              final file = await pdf.generateDiagnosticReport(
                vehicle: vp.activeVehicle!,
                codes: dtcProvider.codes,
                healthScore: vp.healthScore,
                date: DateTime.now(),
              );
              await pdf.shareReport(file);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.vert,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(vertical: 11),
            ),
            child: Text(tp.tr('dtc.export_pdf'),
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          ),
        ),
        const SizedBox(height: 7),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () async {
              await dtc.clearCodes();
              if (mounted) setState(() => _showCleared = true);
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.rouge,
              side: const BorderSide(color: AppColors.rouge),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(vertical: 9),
            ),
            child: Text(dtc.loading ? tp.tr('dtc.clearing') : tp.tr('dtc.clear'),
              style: const TextStyle(fontSize: 11)),
          ),
        ),
        if (dtc.historyCount > 0) ...[
          const SizedBox(height: 10),
          CardWidget(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionLabel(text: tp.tr('dtc.history_section')),
                ...dtc.history.take(5).map((entry) {
                  final codes = (entry['codes'] as List).cast<DtcHistoryEntry>();
                  final timestamp = entry['timestamp'] as String;
                  final mileage = entry['mileage'] as int;
                  final date = timestamp.length >= 10 ? timestamp.substring(0, 10) : timestamp;
                  final isLast = entry == dtc.history.take(5).last;
                  return Container(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      border: isLast ? null : const Border(bottom: BorderSide(color: Color(0xFFF0F0F0), width: 1)),
                    ),
                    child: Row(
                      children: [
                        Text(codes.isEmpty ? '✅' : '⚠️', style: const TextStyle(fontSize: 14)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(codes.isEmpty ? tp.tr('dtc.no_codes_history') : tp.tr('dtc.code_count', {'count': '${codes.length}'}),
                                style: const TextStyle(color: AppColors.noir, fontSize: 10, fontWeight: FontWeight.w600)),
                              Text('$date · ${mileage > 0 ? '${(mileage / 1000).round()}k km' : '-'}',
                                style: const TextStyle(color: AppColors.gris, fontSize: 9)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCleared(TranslationProvider tp) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('✅', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 14),
          Text(tp.tr('dtc.cleared'),
            style: TextStyle(color: AppColors.vert, fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          SizedBox(
            width: 260,
            child: Text(
              tp.tr('dtc.cleared_confirm'),
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.gris, fontSize: 11, height: 1.5)),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => setState(() => _showCleared = false),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.vert,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            ),
            child: Text(tp.tr('dtc.reread'),
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _dtcCodeItem(DtcCode code, bool isLast, TranslationProvider tp) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        border: isLast ? null : const Border(bottom: BorderSide(color: Color(0xFFF0F0F0), width: 1)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(code.code,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.vert,
                )),
              const SizedBox(height: 3),
              b.AppBadge(
                text: code.severity == 'r' ? tp.tr('dtc.critical') : code.severity == 'o' ? tp.tr('dtc.warning') : code.isPending ? tp.tr('dtc.pending_label') : tp.tr('dtc.normal'),
                variant: code.isPending ? 'o' : code.severity,
              ),
            ],
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(code.title,
                  style: const TextStyle(color: AppColors.noir, fontSize: 11, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(code.description,
                  style: const TextStyle(color: AppColors.gris, fontSize: 9, height: 1.4)),
                const SizedBox(height: 3),
                Text('💡 ${code.probableCause}',
                  style: const TextStyle(color: AppColors.bleu, fontSize: 9)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
