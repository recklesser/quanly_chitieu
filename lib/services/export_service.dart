import 'dart:convert';
import 'dart:typed_data';
import 'package:file_saver/file_saver.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/transaction.dart';
import '../utils/format.dart';

/// Xuất báo cáo giao dịch ra CSV hoặc PDF (tải về được trên web/Android/desktop)
class ExportService {
  // ---------------- CSV ----------------
  static String _cell(Object v) => '"${v.toString().replaceAll('"', '""')}"';
  static String _rowToCsv(List<Object> row) => row.map(_cell).join(',');

  static Future<String> exportCsv(List<TxModel> items) async {
    final lines = <String>[
      _rowToCsv(['Ngày', 'Tên', 'Loại', 'Danh mục', 'Số tiền']),
      ...items.map((t) => _rowToCsv([
            formatDate(t.date),
            t.title,
            t.type == TxType.income ? 'Thu nhập' : 'Chi tiêu',
            t.category,
            t.amount.toStringAsFixed(0),
          ])),
    ];
    final bytes = utf8.encode('﻿${lines.join('\r\n')}');
    return (await FileSaver.instance.saveAs(
      name: 'bao_cao_chi_tieu',
      bytes: Uint8List.fromList(bytes),
      fileExtension: 'csv',
      mimeType: MimeType.csv,
    )) ?? '';
  }

  // ---------------- PDF ----------------
  static Future<String> exportPdf(List<TxModel> items) async {
    // Nạp font hỗ trợ tiếng Việt
    final base = await PdfGoogleFonts.robotoRegular();
    final bold = await PdfGoogleFonts.robotoBold();

    final sorted = [...items]..sort((a, b) => b.date.compareTo(a.date));
    final income = items
        .where((t) => t.type == TxType.income)
        .fold(0.0, (s, t) => s + t.amount);
    final expense = items
        .where((t) => t.type == TxType.expense)
        .fold(0.0, (s, t) => s + t.amount);
    final balance = income - expense;

    const blue = PdfColor.fromInt(0xFF3D6FE5);
    const green = PdfColor.fromInt(0xFF16A34A);
    const red = PdfColor.fromInt(0xFFDC2626);
    const lightBlue = PdfColor.fromInt(0xFFEEF3FC);

    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        theme: pw.ThemeData.withFont(base: base, bold: bold),
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          // Tiêu đề
          pw.Container(
            padding: const pw.EdgeInsets.all(18),
            decoration: const pw.BoxDecoration(
              color: blue,
              borderRadius:
                  pw.BorderRadius.all(pw.Radius.circular(10)),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('BÁO CÁO CHI TIÊU',
                        style: pw.TextStyle(
                            color: PdfColors.white,
                            fontSize: 22,
                            fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 2),
                    pw.Text('Ngày xuất: ${formatDate(DateTime.now())}',
                        style: const pw.TextStyle(
                            color: PdfColors.white, fontSize: 11)),
                  ],
                ),
                pw.Text('${items.length} giao dịch',
                    style: const pw.TextStyle(
                        color: PdfColors.white, fontSize: 12)),
              ],
            ),
          ),
          pw.SizedBox(height: 16),
          // Tổng kết
          pw.Row(
            children: [
              _summaryBox('Tổng thu', income, green),
              pw.SizedBox(width: 10),
              _summaryBox('Tổng chi', expense, red),
              pw.SizedBox(width: 10),
              _summaryBox('Số dư', balance, blue),
            ],
          ),
          pw.SizedBox(height: 18),
          // Bảng giao dịch
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(
                color: PdfColors.white, fontWeight: pw.FontWeight.bold),
            headerDecoration: const pw.BoxDecoration(color: blue),
            oddRowDecoration: const pw.BoxDecoration(color: lightBlue),
            cellStyle: const pw.TextStyle(fontSize: 10),
            cellHeight: 24,
            headerAlignments: {
              0: pw.Alignment.centerLeft,
              4: pw.Alignment.centerRight,
            },
            cellAlignments: {
              0: pw.Alignment.centerLeft,
              1: pw.Alignment.centerLeft,
              2: pw.Alignment.center,
              3: pw.Alignment.centerLeft,
              4: pw.Alignment.centerRight,
            },
            headers: ['Ngày', 'Tên', 'Loại', 'Danh mục', 'Số tiền'],
            data: sorted
                .map((t) => [
                      formatDate(t.date),
                      t.title,
                      t.type == TxType.income ? 'Thu' : 'Chi',
                      t.category,
                      '${t.type == TxType.income ? '+' : '-'}${formatMoney(t.amount)}',
                    ])
                .toList(),
          ),
          pw.SizedBox(height: 12),
          pw.Divider(color: PdfColors.grey400),
          pw.Text('Tạo bởi ứng dụng Quản lý chi tiêu',
              style:
                  const pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),
        ],
      ),
    );

    final bytes = await doc.save();
    return (await FileSaver.instance.saveAs(
      name: 'bao_cao_chi_tieu',
      bytes: bytes,
      fileExtension: 'pdf',
      mimeType: MimeType.pdf,
    )) ?? '';
  }

  static pw.Widget _summaryBox(String label, double value, PdfColor color) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.all(12),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: color, width: 1),
          borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(label,
                style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
            pw.SizedBox(height: 4),
            pw.Text(formatMoney(value),
                style: pw.TextStyle(
                    fontSize: 14, fontWeight: pw.FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }
}
