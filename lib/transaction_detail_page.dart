import 'package:flutter/material.dart';

class TransactionDetailPage extends StatelessWidget {
  final Map<String, dynamic> transaction;

  const TransactionDetailPage({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f7fb),

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,

        iconTheme: const IconThemeData(color: Color(0xff0F172A)),

        title: const Text(
          "Detail Transaksi",
          style: TextStyle(
            color: Color(0xff0F172A),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),

        child: Column(
          children: [
            // HEADER
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),

              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xff1E3A8A), Color(0xff2563EB)],
                ),

                borderRadius: BorderRadius.circular(28),
              ),

              child: Column(
                children: [
                  const Icon(Icons.receipt_long, color: Colors.white, size: 50),

                  const SizedBox(height: 16),

                  Text(
                    transaction['title'] ?? "-",
                    textAlign: TextAlign.center,

                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    "Rp ${transaction['amount']}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            detailCard(
              icon: Icons.category_outlined,
              title: "Jenis",
              value: transaction['type']?.toString() ?? "-",
            ),

            detailCard(
              icon: Icons.person_outline,
              title: "Customer",
              value: transaction['customer']?.toString() ?? "-",
            ),

            detailCard(
              icon: Icons.payments_outlined,
              title: "Metode",
              value: transaction['method']?.toString() ?? "-",
            ),

            detailCard(
              icon: Icons.notes_outlined,
              title: "Catatan",
              value: transaction['note']?.toString() ?? "-",
            ),

            detailCard(
              icon: Icons.access_time,
              title: "Tanggal",
              value: transaction['date']?.toString() ?? "-",
            ),
          ],
        ),
      ),
    );
  }

  Widget detailCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),

            decoration: BoxDecoration(
              color: const Color(0xffDBEAFE),
              borderRadius: BorderRadius.circular(16),
            ),

            child: Icon(icon, color: const Color(0xff2563EB)),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  title,

                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),

                const SizedBox(height: 4),

                Text(
                  value,

                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color(0xff0F172A),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
