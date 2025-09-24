import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import 'package:noviindus_patientapp/Provider/registerprovider.dart';

Future<void> generateAndPrintPdf(RegisterProvider provider) async {
  final pdf = pw.Document();
  final currentDate = DateTime.now();

  // Load logo from assets
  final logoBytes = await rootBundle.load('assets/addlogo.png');
  final logoImage = pw.MemoryImage(logoBytes.buffer.asUint8List());

  // Custom dotted divider widget
 // Custom dotted divider widget
pw.Widget dottedDivider() {
  return pw.Container(
    height: 1,
    margin: const pw.EdgeInsets.symmetric(vertical: 6),
    child: pw.LayoutBuilder(
      builder: (context, constraints) {
        final boxWidth = constraints?.constrainWidth() ?? 0; // safe null check
        const double dashWidth = 4;
        const double dashSpace = 2;
        final int dashCount = boxWidth > 0 ? (boxWidth / (dashWidth + dashSpace)).floor() : 0;

        return pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: List.generate(dashCount, (_) {
            return pw.SizedBox(
              width: dashWidth,
              height: 1,
              child: pw.DecoratedBox(
                decoration: pw.BoxDecoration(color: PdfColors.black),
              ),
            );
          }),
        );
      },
    ),
  );
}


  pdf.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(20),
      build: (pw.Context context) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // Top Row: Logo + Clinic Details
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Container(
                  height: 80,
                  width: 80,
                  child: pw.Image(logoImage, fit: pw.BoxFit.contain),
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text("KUMARAKOM",
                        style: pw.TextStyle(
                            fontSize: 16, fontWeight: pw.FontWeight.bold)),
                    pw.Text("Cheepunkal P.O. Kumarakom,\nKottayam, Kerala - 686563"),
                    pw.Text("Email: unknown@gmail.com"),
                    pw.Text("Mob: +91 9876543210 | +91 9786543210"),
                    pw.Text("Doctor: Dr. John Doe"),
                  ],
                ),
              ],
            ),

            pw.SizedBox(height: 10),
            pw.Divider(),

            // Patient Details
            pw.SizedBox(height: 10),
            pw.Text("Patient Details",
                style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.green)),

            pw.SizedBox(height: 8),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Left column
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text("Name     : ${provider.name}"),
                    pw.Text("Address  : ${provider.address}"),
                    pw.Text("WhatsApp : ${provider.phone}"),
                  ],
                ),
                // Right column
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text("Date  : ${DateFormat('dd/MM/yyyy').format(provider.selectedDate)}"),
                    pw.Text("Time  : ${DateFormat('hh:mm a').format(provider.selectedDate)}"),
                  ],
                ),
              ],
            ),

            pw.SizedBox(height: 10),
            dottedDivider(),

            // Treatments table header
            pw.Container(
              color: PdfColors.green,
              padding: const pw.EdgeInsets.all(6),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text("Treatment", style: pw.TextStyle(color: PdfColors.white)),
                  pw.Text("Price", style: pw.TextStyle(color: PdfColors.white)),
                  pw.Text("Male", style: pw.TextStyle(color: PdfColors.white)),
                  pw.Text("Female", style: pw.TextStyle(color: PdfColors.white)),
                  pw.Text("Total", style: pw.TextStyle(color: PdfColors.white)),
                ],
              ),
            ),

            // Treatments list
          // Treatments list
if (provider.selectedTreatments.isNotEmpty)
  ...provider.selectedTreatments.map((treatmentId) {
    final treatment =
        provider.treatments.firstWhere((t) => t.id == treatmentId);
    final male = provider.maleCount(treatmentId);
    final female = provider.femaleCount(treatmentId);

    // Convert price safely to double
    final double price = double.tryParse(treatment.price.toString()) ?? 0.0;
    final double total = (male + female) * price;

    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(treatment.name),
          pw.Text("₹${price.toStringAsFixed(2)}"),
          pw.Text(male.toString()),
          pw.Text(female.toString()),
          pw.Text("₹${total.toStringAsFixed(2)}"),
        ],
      ),
    );
  }),

            pw.SizedBox(height: 10),
            dottedDivider(),

            // Totals
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text("Total Amount : ₹${provider.totalAmount}"),
                  pw.Text("Discount     : ₹${provider.discount}"),
                  pw.Text("Advance      : ₹${provider.advance}"),
                  dottedDivider(),
                  pw.Text("Balance      : ₹${provider.balance}",
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                ],
              ),
            ),

            pw.SizedBox(height: 20),

            // Footer
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Text("Thank you for choosing us",
                  style: pw.TextStyle(
                      color: PdfColors.green, fontWeight: pw.FontWeight.bold)),
            ),
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Text(
                  "Your well-being is our commitment, and we're honored\n"
                  "you've entrusted us with your health journey."),
            ),
          ],
        );
      },
    ),
  );

  // Show PDF preview
  await Printing.layoutPdf(
    onLayout: (format) async => pdf.save(),
  );
}
