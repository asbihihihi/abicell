import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import 'dart:typed_data';
import 'database_helper.dart';

class ReceiptPage extends StatelessWidget {
  final List<Map<String, dynamic>> cartItems;
  final int totalAmount;
  final int moneyPaid;
  final int changeAmount;

  final String customerName;
  final String paymentMethod;

  const ReceiptPage({
    super.key,
    required this.cartItems,
    required this.totalAmount,
    required this.moneyPaid,
    required this.changeAmount,
    this.customerName = "Umum",
    this.paymentMethod = "Cash",
  });

  Future<Uint8List> _generatePdf(PdfPageFormat format) async {
    final pdf = pw.Document();

    final String receiptCode =
        "TRX-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}";

    final String formattedDate = DateFormat(
      'dd MMM yyyy, HH:mm',
    ).format(DateTime.now());

    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll57,
        margin: const pw.EdgeInsets.all(12),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              // ================= HEADER =================
              pw.Text(
                "ABICELL & BRILINK",
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              pw.Text(
                "Desa Susukan, Kec. Sumbang",
                style: const pw.TextStyle(fontSize: 8),
              ),
              pw.Text(
                "WA: 0822-4360-5011",
                style: const pw.TextStyle(fontSize: 8),
              ),

              pw.SizedBox(height: 6),
              pw.Divider(),

              // ================= TRANSACTION INFO =================
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    "ID: $receiptCode",
                    style: const pw.TextStyle(fontSize: 7),
                  ),
                  pw.Text(
                    formattedDate,
                    style: const pw.TextStyle(fontSize: 7),
                  ),
                ],
              ),

              pw.SizedBox(height: 6),

              // ================= CUSTOMER INFO =================
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    "Customer: ${customerName.isEmpty ? "Umum" : customerName}",
                    style: const pw.TextStyle(fontSize: 7),
                  ),
                  pw.Text(
                    "Pay: $paymentMethod",
                    style: const pw.TextStyle(fontSize: 7),
                  ),
                ],
              ),

              pw.SizedBox(height: 8),
              pw.Divider(),

              // ================= ITEM LIST =================
              pw.Column(
                children: cartItems.map((item) {
                  final int qty = item['quantity'] ?? 0;
                  final int price = item['sellPrice'] ?? 0;
                  final int subTotal = qty * price;

                  return pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 4),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          item['name'] ?? "-",
                          style: pw.TextStyle(
                            fontSize: 9,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text(
                              "$qty x ${currencyFormat.format(price)}",
                              style: const pw.TextStyle(fontSize: 8),
                            ),
                            pw.Text(
                              currencyFormat.format(subTotal),
                              style: const pw.TextStyle(fontSize: 8),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),

              pw.Divider(),

              // ================= TOTAL =================
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    "TOTAL",
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    currencyFormat.format(totalAmount),
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),

              pw.SizedBox(height: 4),

              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text("BAYAR", style: const pw.TextStyle(fontSize: 8)),
                  pw.Text(
                    currencyFormat.format(moneyPaid),
                    style: const pw.TextStyle(fontSize: 8),
                  ),
                ],
              ),

              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text("KEMBALI", style: const pw.TextStyle(fontSize: 8)),
                  pw.Text(
                    currencyFormat.format(changeAmount),
                    style: const pw.TextStyle(fontSize: 8),
                  ),
                ],
              ),

              pw.SizedBox(height: 10),
              pw.Divider(),

              // ================= FOOTER =================
              pw.Text(
                "Terima kasih telah berbelanja",
                style: pw.TextStyle(
                  fontSize: 8,
                  fontStyle: pw.FontStyle.italic,
                ),
              ),
              pw.Text(
                "Simpan struk ini sebagai bukti transaksi",
                style: const pw.TextStyle(fontSize: 7),
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f7fb),

      appBar: AppBar(
        title: const Text(
          "Struk Pembayaran",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
      ),

      body: Column(
        children: [
          Expanded(child: PdfPreview(build: (format) => _generatePdf(format))),

          Container(
            padding: const EdgeInsets.all(18),
            color: Colors.white,
            child: SizedBox(
              width: double.infinity,
              height: 50,

              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff1E3A8A),
                ),

                onPressed: () async {
                  try {
                    for (var item in cartItems) {
                      int? id = item['id'];
                      int? qty = item['quantity'];
                      int? stock = item['stock'];

                      if (id != null && qty != null && stock != null) {
                        await DatabaseHelper.instance.updateProductStock(
                          id,
                          stock - qty,
                        );
                      }
                    }

                    if (context.mounted) {
                      Navigator.popUntil(context, (route) => route.isFirst);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Transaksi Sukses!"),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  } catch (e) {
                    debugPrint("Error: $e");
                  }
                },

                child: const Text(
                  "Selesaikan Transaksi",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
