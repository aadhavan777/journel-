import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import '../models/journal_entry.dart';
import '../models/mood_type.dart';
import '../utils/date_formatter.dart';

class ExportService {
  static Future<File> exportToTxt(List<JournalEntry> entries) async {
    final buffer = StringBuffer();
    buffer.writeln('==========================================');
    buffer.writeln('CHRONICLE JOURNAL EXPORT');
    buffer.writeln('Exported on: ${DateFormatter.formatFullDate(DateTime.now())}');
    buffer.writeln('Total Entries: ${entries.length}');
    buffer.writeln('==========================================\n\n');

    for (final entry in entries) {
      buffer.writeln('--- ${entry.title.isEmpty ? 'Untitled Entry' : entry.title} ---');
      buffer.writeln('Date: ${DateFormatter.formatFullDate(entry.createdAt)} ${DateFormatter.formatTime(entry.createdAt)}');
      buffer.writeln('Mood: ${entry.mood.emoji} ${entry.mood.label}');
      buffer.writeln('Category: ${entry.categoryId}');
      if (entry.tags.isNotEmpty) {
        buffer.writeln('Tags: #${entry.tags.join(', #')}');
      }
      buffer.writeln('\n${entry.content}\n');
      buffer.writeln('------------------------------------------\n');
    }

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/Chronicle_Export_${DateTime.now().millisecondsSinceEpoch}.txt');
    await file.writeAsString(buffer.toString());
    return file;
  }

  static Future<void> exportToPdf(List<JournalEntry> entries) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return [
            pw.Header(
              level: 0,
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('CHRONICLE JOURNAL', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                  pw.Text(DateFormatter.formatShortDate(DateTime.now())),
                ],
              ),
            ),
            pw.SizedBox(height: 20),
            ...entries.map((entry) {
              return pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 20),
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey300),
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          entry.title.isEmpty ? 'Untitled Entry' : entry.title,
                          style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
                        ),
                        pw.Text(
                          DateFormatter.formatShortDate(entry.createdAt),
                          style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
                        ),
                      ],
                    ),
                    pw.SizedBox(height: 6),
                    pw.Text('Mood: ${entry.mood.label} | Category: ${entry.categoryId}',
                        style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600)),
                    pw.Divider(),
                    pw.SizedBox(height: 6),
                    pw.Text(entry.content, style: const pw.TextStyle(fontSize: 11)),
                  ],
                ),
              );
            }),
          ];
        },
      ),
    );

    await Printing.sharePdf(bytes: await pdf.save(), filename: 'Chronicle_Journal_${DateTime.now().millisecondsSinceEpoch}.pdf');
  }
}
