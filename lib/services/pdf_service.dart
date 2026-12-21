import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/khata_models.dart';
import 'khata_store.dart';

/// Creates printable/shareable PDF statements and individual payout slips.
class PdfService {
  static Future<pw.Font?> _safeBengaliFont() async {
    try {
      return await PdfGoogleFonts.notoSansBengaliRegular();
    } catch (_) {
      return null;
    }
  }

  static Future<void> exportMonthlyStatement(KhataStore store) async {
    final font = await _safeBengaliFont();
    final theme = font != null ? pw.ThemeData.withFont(base: font) : null;
    final doc = pw.Document(theme: theme);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'Khata Pro - Monthly Statement',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text('Khata: ${store.settings.activeKhata}'),
              ],
            ),
          ),
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#ECFDF5'),
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
              children: [
                pw.Text('Cash In: BDT ${store.totalCashIn.toStringAsFixed(0)}'),
                pw.Text(
                    'Cash Out: BDT ${store.totalCashOut.toStringAsFixed(0)}'),
                pw.Text('Net: BDT ${store.netBalance.toStringAsFixed(0)}'),
                pw.Text(
                    'Payouts: BDT ${store.totalPayouts.toStringAsFixed(0)}'),
              ],
            ),
          ),
          pw.SizedBox(height: 16),
          pw.TableHelper.fromTextArray(
            headers: ['Date', 'Title', 'Khata', 'Method', 'Type', 'Amount (BDT)'],
            data: store.transactions
                .map((tx) => [
                      tx.date,
                      tx.title,
                      tx.khata,
                      tx.method,
                      tx.type == 'in' ? 'IN' : tx.category,
                      tx.amount.toStringAsFixed(0),
                    ])
                .toList(),
          ),
        ],
      ),
    );

    final bytes = await doc.save();
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'khata_pro_statement.pdf',
    );
  }

  static Future<void> exportPersonSlip(PayoutRecipient person) async {
    final font = await _safeBengaliFont();
    final theme = font != null ? pw.ThemeData.withFont(base: font) : null;
    final doc = pw.Document(theme: theme);

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'Khata Pro - Payment Slip (Not Baki)',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 4),
            pw.Text('Recipient: ${person.name} (${person.category})'),
            pw.Divider(color: PdfColor.fromHex('#F59E0B'), thickness: 2),
            pw.SizedBox(height: 10),
            pw.TableHelper.fromTextArray(
              headers: ['Date', 'Purpose', 'Method', 'Khata', 'Amount (BDT)'],
              data: person.entries
                  .map((e) => [
                        e.date,
                        e.purpose,
                        e.method,
                        e.khata,
                        e.amount.toStringAsFixed(0),
                      ])
                  .toList(),
            ),
            pw.SizedBox(height: 14),
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Text(
                'Total Given: BDT ${person.totalGiven.toStringAsFixed(0)}',
                style:
                    pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );

    final bytes = await doc.save();
    final safeName = person.name.replaceAll(RegExp(r'[^a-zA-Z0-9]+'), '_');
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'slip_$safeName.pdf',
    );
  }
}
