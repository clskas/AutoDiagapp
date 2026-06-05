import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart' show Share, XFile;
import 'package:path_provider/path_provider.dart';
import '../models/vehicle.dart';
import '../models/dtc_code.dart';

class PdfService {
  Future<File> generateDiagnosticReport({
    required Vehicle vehicle,
    required List<DtcCode> codes,
    required int healthScore,
    required DateTime date,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (ctx) => [
          pw.Header(
            level: 0,
            child: pw.Text('AutoDiag — Rapport de Diagnostic',
              style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: PdfColors.green800)),
          ),
          pw.SizedBox(height: 16),
          pw.Header(level: 1, text: 'Informations véhicule'),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            children: [
              _row('Marque/Modèle', vehicle.displayName),
              _row('Année', '${vehicle.year}'),
              _row('Immatriculation', vehicle.licensePlate),
              _row('Kilométrage', '${vehicle.mileage} km'),
              if (vehicle.vin != null) _row('VIN', vehicle.vin!),
              _row('Date du diagnostic', '${date.day}/${date.month}/${date.year}'),
            ],
          ),
          pw.SizedBox(height: 16),
          pw.Header(level: 1, text: 'Score de santé'),
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromInt(healthScore > 75 ? 0xFFEAF3DE : healthScore > 50 ? 0xFFFEF3E8 : 0xFFFCEBEB),
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
            ),
            child: pw.Text('$healthScore/100',
              style: pw.TextStyle(fontSize: 28, fontWeight: pw.FontWeight.bold)),
          ),
          pw.SizedBox(height: 16),
          if (codes.isNotEmpty) ...[
            pw.Header(level: 1, text: 'Codes défaut (DTC)'),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey300),
              children: [
                pw.TableRow(
                  decoration: pw.BoxDecoration(color: PdfColors.grey200),
                  children: ['Code', 'Sévérité', 'Description', 'Cause probable']
                    .map((h) => pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text(h, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9)),
                    )).toList(),
                ),
                ...codes.map((c) => pw.TableRow(
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text(c.code, style: const pw.TextStyle(fontSize: 9)),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text(c.severity == 'r' ? 'Critique' : c.severity == 'o' ? 'Attention' : 'Normal',
                        style: pw.TextStyle(fontSize: 9)),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text(c.title, style: const pw.TextStyle(fontSize: 9)),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text(c.probableCause, style: const pw.TextStyle(fontSize: 9)),
                    ),
                  ],
                )),
              ],
            ),
          ] else
            pw.Text('✅ Aucun code défaut détecté.',
              style: pw.TextStyle(color: PdfColors.green700, fontSize: 12)),
          pw.SizedBox(height: 32),
          pw.Divider(),
          pw.Text('Généré par AutoDiag — Diagnostic OBD-II Intelligent',
            style: pw.TextStyle(color: PdfColors.grey500, fontSize: 8)),
        ],
      ),
    );

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/AutoDiag_${vehicle.licensePlate.replaceAll(' ', '_')}_$date.pdf');
    await file.writeAsBytes(await pdf.save());
    return file;
  }

  pw.TableRow _row(String label, String value) {
    return pw.TableRow(
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.all(6),
          child: pw.Text(label, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9)),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.all(6),
          child: pw.Text(value, style: const pw.TextStyle(fontSize: 9)),
        ),
      ],
    );
  }

  Future<File> generateFleetReport({
    required List<Vehicle> vehicles,
    required Map<String, int> scores,
    required Map<String, int> alerts,
    required DateTime date,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (ctx) => [
          pw.Header(
            level: 0,
            child: pw.Text('AutoDiag — Rapport de Flotte',
              style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: PdfColors.green800)),
          ),
          pw.SizedBox(height: 8),
          pw.Text('Généré le ${date.day}/${date.month}/${date.year}',
            style: const pw.TextStyle(color: PdfColors.grey600, fontSize: 10)),
          pw.SizedBox(height: 16),
          pw.Header(level: 1, text: 'Résumé'),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            children: [
              _row('Nombre de véhicules', '${vehicles.length}'),
              _row('Score moyen', '${scores.isEmpty ? 0 : scores.values.fold(0, (a, b) => a + b) ~/ scores.length}/100'),
              _row('Alertes totales', '${alerts.values.fold(0, (a, b) => a + b)}'),
            ],
          ),
          pw.SizedBox(height: 16),
          pw.Header(level: 1, text: 'Détail des véhicules'),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            children: [
              pw.TableRow(
                decoration: pw.BoxDecoration(color: PdfColors.grey200),
                children: ['Véhicule', 'Immatriculation', 'Score', 'Alertes']
                  .map((h) => pw.Padding(
                    padding: const pw.EdgeInsets.all(6),
                    child: pw.Text(h, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9)),
                  )).toList(),
              ),
              ...vehicles.map((v) => pw.TableRow(
                children: [
                  pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text(v.shortName, style: const pw.TextStyle(fontSize: 9))),
                  pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text(v.licensePlate, style: const pw.TextStyle(fontSize: 9))),
                  pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('${scores[v.id] ?? 72}/100', style: const pw.TextStyle(fontSize: 9))),
                  pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('${alerts[v.id] ?? 0}', style: const pw.TextStyle(fontSize: 9))),
                ],
              )),
            ],
          ),
          pw.SizedBox(height: 32),
          pw.Divider(),
          pw.Text('Généré par AutoDiag — Diagnostic OBD-II Intelligent',
            style: pw.TextStyle(color: PdfColors.grey500, fontSize: 8)),
        ],
      ),
    );

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/AutoDiag_Flotte_${date.day}_${date.month}_$date.pdf');
    await file.writeAsBytes(await pdf.save());
    return file;
  }

  Future<void> shareReport(File file) async {
    await Share.shareXFiles([XFile(file.path)], text: 'AutoDiag - Rapport de diagnostic');
  }
}
