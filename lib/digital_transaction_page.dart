import 'package:flutter/material.dart';

import 'database_helper.dart';

class DigitalTransactionPage extends StatefulWidget {
  const DigitalTransactionPage({super.key});

  @override
  State<DigitalTransactionPage> createState() =>
      _DigitalTransactionPageState();
}

class _DigitalTransactionPageState
    extends State<DigitalTransactionPage> {
  final customerController = TextEditingController();

  final amountController = TextEditingController();

  final noteController = TextEditingController();

  String selectedType = "Transfer Bank";

  final List<String> transactionTypes = [
    "Transfer Bank",
    "Tarik Tunai",
    "Top Up E-Wallet",
    "Bayar Tagihan",
    "Pulsa",
    "Paket Data",
    "Token Listrik",
    "Tiket",
  ];

  // SIMPAN TRANSAKSI
  Future<void> saveTransaction() async {
    if (customerController.text.isEmpty ||
        amountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Data belum lengkap"),
        ),
      );

      return;
    }

    await DatabaseHelper.instance.insertTransaction({
      'title': selectedType,
      'type': 'Digital',
      'amount': int.parse(amountController.text),
      'method': customerController.text,
      'date': DateTime.now().toString(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Transaksi berhasil disimpan"),
      ),
    );

    customerController.clear();
    amountController.clear();
    noteController.clear();

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f7fb),

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,

        title: const Text(
          "Transaksi Digital",

          style: TextStyle(
            color: Color(0xff0F172A),
            fontWeight: FontWeight.bold,
          ),
        ),

        iconTheme: const IconThemeData(
          color: Color(0xff0F172A),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            // HEADER
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),

              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xff1E3A8A),
                    Color(0xff2563EB),
                  ],
                ),

                borderRadius: BorderRadius.circular(28),
              ),

              child: const Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  Icon(
                    Icons.account_balance_wallet,
                    color: Colors.white,
                    size: 42,
                  ),

                  SizedBox(height: 16),

                  Text(
                    "Input Transaksi Digital",

                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 8),

                  Text(
                    "Catat transaksi transfer,\nE-Wallet, tarik tunai dan lainnya",

                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // JENIS TRANSAKSI
            const Text(
              "Jenis Transaksi",

              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 10),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
              ),

              decoration: BoxDecoration(
                color: Colors.white,

                borderRadius:
                    BorderRadius.circular(20),
              ),

              child: DropdownButtonFormField(
                value: selectedType,

                decoration: const InputDecoration(
                  border: InputBorder.none,
                ),

                items: transactionTypes.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type),
                  );
                }).toList(),

                onChanged: (value) {
                  setState(() {
                    selectedType = value!;
                  });
                },
              ),
            ),

            const SizedBox(height: 22),

            // NAMA CUSTOMER
            field(
              controller: customerController,
              hint: "Nama Customer",
              icon: Icons.person_outline,
            ),

            const SizedBox(height: 18),

            // NOMINAL
            field(
              controller: amountController,
              hint: "Nominal",
              icon: Icons.payments_outlined,
              isNumber: true,
            ),

            const SizedBox(height: 18),

            // CATATAN
            field(
              controller: noteController,
              hint: "Catatan / No Tujuan",
              icon: Icons.notes_outlined,
            ),

            const SizedBox(height: 30),

            // BUTTON SIMPAN
            SizedBox(
              width: double.infinity,
              height: 58,

              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      const Color(0xff1E3A8A),

                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(18),
                  ),
                ),

                onPressed: saveTransaction,

                child: const Text(
                  "Simpan Transaksi",

                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // FIELD
  static Widget field({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isNumber = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
      ),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(20),
      ),

      child: TextField(
        controller: controller,

        keyboardType: isNumber
            ? TextInputType.number
            : TextInputType.text,

        decoration: InputDecoration(
          border: InputBorder.none,

          hintText: hint,

          icon: Icon(
            icon,
            color: const Color(0xff1E3A8A),
          ),
        ),
      ),
    );
  }
}

