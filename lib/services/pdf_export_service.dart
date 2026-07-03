import 'dart:io';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../domain/note.dart';

class PdfExportService {
  static Future<void> exportNotesToPdf({
    required String username,
    required List<Note> notes,
  }) async {
    final doc = pw.Document();

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Catatku',
                style: pw.TextStyle(
                  fontSize: 22,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 6),
              pw.Text(
                'User: $username',
                style: pw.TextStyle(fontSize: 12),
              ),
              pw.SizedBox(height: 16),
              pw.Text(
                'Daftar Catatan',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 10),
              if (notes.isEmpty)
                pw.Text('Belum ada catatan.', style: pw.TextStyle(fontSize: 12))
              else
                pw.TableHelper.fromTextArray(
                  headers: ['Tanggal', 'Judul', 'Isi'],
                  data: notes.map((n) {
                    final created = DateTime.fromMillisecondsSinceEpoch(n.createdAt);
                    final formattedDate =
                        '${created.day.toString().padLeft(2, '0')}/${created.month.toString().padLeft(2, '0')}/${created.year}';
                    return [formattedDate, n.title, n.content];
                  }).toList(),
                  headerStyle: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                  ),
                  cellStyle: const pw.TextStyle(fontSize: 9),
                  headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
                  cellAlignment: pw.Alignment.topLeft,
                  columnWidths: {
                    0: const pw.FlexColumnWidth(1),
                    1: const pw.FlexColumnWidth(2),
                    2: const pw.FlexColumnWidth(4),
                  },
                ),
            ],
          );
        },
      ),
    );

    // printing/display is paling kompatibel lintas device (mobile/web).
    await Printing.layoutPdf(
      onLayout: (format) async => doc.save(),
    );

    // Catatan: Printing.layoutPdf biasanya membuka dialog share/print.
    // Kalau Anda ingin menyimpan file fisik, perlu implementasi tambahan.
    if (Platform.isAndroid || Platform.isIOS) {
      // no-op
    }
  }
}

