import 'dart:convert';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/leave_request.dart';
import '../models/exit_permit_request.dart';
import '../models/company_settings.dart';
import 'package:intl/intl.dart' as intl;

class PdfService {
  static Future<void> generateLeaveRequestPdf(
    LeaveRequest request,
    CompanySettings? settings,
  ) async {
    final pdf = pw.Document();
    final regular = await PdfGoogleFonts.amiriRegular();
    final bold = await PdfGoogleFonts.amiriBold();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        theme: pw.ThemeData.withFont(base: regular, bold: bold),
        build: (pw.Context context) {
          return pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                _buildHeader(settings),
                pw.SizedBox(height: 20),
                pw.Center(
                  child: pw.Text(
                    'طلب إجازة',
                    style: pw.TextStyle(
                      fontSize: 22,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.SizedBox(height: 20),
                _buildInfoRow('اسم الموظف:', request.employeeName),
                _buildInfoRow('نوع الإجازة:', request.type),
                _buildInfoRow(
                  'تاريخ البدء:',
                  intl.DateFormat('yyyy/MM/dd').format(request.startDate),
                ),
                _buildInfoRow(
                  'تاريخ الانتهاء:',
                  intl.DateFormat('yyyy/MM/dd').format(request.endDate),
                ),
                _buildInfoRow('السبب:', request.reason),
                pw.SizedBox(height: 10),
                _buildInfoRow('الحالة:', request.status.nameArabic),
                if (request.supervisorComment != null &&
                    request.supervisorComment!.isNotEmpty)
                  _buildInfoRow('ملاحظات المشرف:', request.supervisorComment!),
                if (request.managerComment != null &&
                    request.managerComment!.isNotEmpty)
                  _buildInfoRow('ملاحظات المدير:', request.managerComment!),
                pw.Divider(),
                pw.SizedBox(height: 20),
                pw.Text(
                  'التوقيعات:',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    _buildSignatureBox(
                      'توقيع الموظف',
                      request.employeeSignature,
                    ),
                    _buildSignatureBox(
                      'توقيع المشرف',
                      request.supervisorSignature,
                    ),
                    _buildSignatureBox(
                      'توقيع المدير',
                      request.managerSignature,
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  static Future<void> generateExitPermitPdf(
    ExitPermitRequest request,
    CompanySettings? settings,
  ) async {
    final pdf = pw.Document();
    final regular = await PdfGoogleFonts.amiriRegular();
    final bold = await PdfGoogleFonts.amiriBold();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        theme: pw.ThemeData.withFont(base: regular, bold: bold),
        build: (pw.Context context) {
          return pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                _buildHeader(settings),
                pw.SizedBox(height: 20),
                pw.Center(
                  child: pw.Text(
                    'إذن خروج',
                    style: pw.TextStyle(
                      fontSize: 22,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.SizedBox(height: 20),
                _buildInfoRow('اسم الموظف:', request.employeeName),
                _buildInfoRow(
                  'التاريخ:',
                  intl.DateFormat('yyyy/MM/dd').format(request.date),
                ),
                _buildInfoRow('وقت الخروج:', request.startTime),
                _buildInfoRow('وقت العودة المتوقع:', request.endTime),
                _buildInfoRow('السبب:', request.reason),
                pw.SizedBox(height: 10),
                _buildInfoRow('الحالة:', request.status.nameArabic),
                if (request.supervisorComment != null &&
                    request.supervisorComment!.isNotEmpty)
                  _buildInfoRow('ملاحظات المشرف:', request.supervisorComment!),
                if (request.managerComment != null &&
                    request.managerComment!.isNotEmpty)
                  _buildInfoRow('ملاحظات المدير:', request.managerComment!),
                pw.Divider(),
                pw.SizedBox(height: 20),
                pw.Text(
                  'التوقيعات:',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    _buildSignatureBox(
                      'توقيع الموظف',
                      request.employeeSignature,
                    ),
                    _buildSignatureBox(
                      'توقيع المشرف',
                      request.supervisorSignature,
                    ),
                    _buildSignatureBox(
                      'توقيع المدير',
                      request.managerSignature,
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  static Future<void> generateEmployeeSummaryPdf(
    String employeeName,
    List<LeaveRequest> leaves,
    List<ExitPermitRequest> exits,
    CompanySettings? settings,
  ) async {
    final pdf = pw.Document();
    final regular = await PdfGoogleFonts.amiriRegular();
    final bold = await PdfGoogleFonts.amiriBold();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        theme: pw.ThemeData.withFont(base: regular, bold: bold),
        build: (pw.Context context) {
          return [
            pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  _buildHeader(settings),
                  pw.SizedBox(height: 20),
                  pw.Center(
                    child: pw.Text(
                      'ملخص طلبات الموظف: $employeeName',
                      style: pw.TextStyle(
                        fontSize: 20,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                  pw.SizedBox(height: 20),
                  pw.Text(
                    'طلبات الإجازة:',
                    style: pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.TableHelper.fromTextArray(
                    context: context,
                    data: <List<String>>[
                      <String>['النوع', 'من', 'إلى', 'الحالة'],
                      ...leaves.map(
                        (r) => [
                          r.type,
                          intl.DateFormat('yyyy/MM/dd').format(r.startDate),
                          intl.DateFormat('yyyy/MM/dd').format(r.endDate),
                          r.status.nameArabic,
                        ],
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 20),
                  pw.Text(
                    'أذونات الخروج:',
                    style: pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.TableHelper.fromTextArray(
                    context: context,
                    data: <List<String>>[
                      <String>['التاريخ', 'الوقت', 'الحالة'],
                      ...exits.map(
                        (r) => [
                          intl.DateFormat('yyyy/MM/dd').format(r.date),
                          '${r.startTime} - ${r.endTime}',
                          r.status.nameArabic,
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  static pw.Widget _buildHeader(CompanySettings? settings) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              settings?.name ?? 'اسم الشركة',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
            if (settings?.address != null)
              pw.Text(
                settings!.address!,
                style: const pw.TextStyle(fontSize: 12),
              ),
            if (settings?.phone != null)
              pw.Text(
                settings!.phone!,
                style: const pw.TextStyle(fontSize: 12),
              ),
          ],
        ),
        if (settings?.logoBase64 != null)
          pw.Image(
            pw.MemoryImage(base64Decode(settings!.logoBase64!)),
            width: 60,
            height: 60,
          )
        else
          pw.SizedBox(width: 60, height: 60),
      ],
    );
  }

  static pw.Widget _buildInfoRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        children: [
          pw.Text(label, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(width: 10),
          pw.Text(value),
        ],
      ),
    );
  }

  static pw.Widget _buildSignatureBox(String title, String? signatureBase64) {
    return pw.Column(
      children: [
        pw.Text(title, style: const pw.TextStyle(fontSize: 12)),
        pw.SizedBox(height: 5),
        if (signatureBase64 != null)
          pw.Container(
            width: 80,
            height: 40,
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey),
            ),
            child: pw.Image(pw.MemoryImage(base64Decode(signatureBase64))),
          )
        else
          pw.Container(
            width: 80,
            height: 40,
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey300),
            ),
            child: pw.Center(
              child: pw.Text(
                '__________',
                style: const pw.TextStyle(color: PdfColors.grey300),
              ),
            ),
          ),
      ],
    );
  }
}
