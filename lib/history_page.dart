import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'transaction_detail_page.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<Map<String, dynamic>> transactions = [];

  String selectedFilter = "Semua";
  String selectedDateFilter = "Semua";

  @override
  void initState() {
    super.initState();
    loadTransactions();
  }

  Future<void> loadTransactions() async {
    final data = await DatabaseHelper.instance.readTransactions();

    setState(() {
      transactions = data;
    });
  }

  List<Map<String, dynamic>> get filteredTransactions {
    List<Map<String, dynamic>> result = transactions;

    // FILTER JENIS
    if (selectedFilter != "Semua") {
      result = result.where((item) {
        return item['type'] == selectedFilter;
      }).toList();
    }

    // FILTER TANGGAL
    if (selectedDateFilter != "Semua") {
      final now = DateTime.now();

      result = result.where((item) {
        if (item['date'] == null) return false;

        try {
          final itemDate = DateTime.parse(item['date']);

          if (selectedDateFilter == "Hari Ini") {
            return itemDate.year == now.year &&
                itemDate.month == now.month &&
                itemDate.day == now.day;
          }

          if (selectedDateFilter == "Kemarin") {
            final yesterday = now.subtract(const Duration(days: 1));

            return itemDate.year == yesterday.year &&
                itemDate.month == yesterday.month &&
                itemDate.day == yesterday.day;
          }

          if (selectedDateFilter == "7 Hari") {
            return itemDate.isAfter(now.subtract(const Duration(days: 7)));
          }

          return true;
        } catch (e) {
          return false;
        }
      }).toList();
    }

    return result;
  }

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
          "Riwayat Transaksi",

          style: TextStyle(
            color: Color(0xff0F172A),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: Column(
        children: [
          // HEADER FILTER
          Padding(
            padding: const EdgeInsets.all(18),

            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,

                  children: [
                    const Text(
                      "Semua Riwayat",

                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff0F172A),
                      ),
                    ),

                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),

                      decoration: BoxDecoration(
                        color: Colors.white,

                        borderRadius: BorderRadius.circular(14),
                      ),

                      child: DropdownButtonHideUnderline(
                        child: DropdownButton(
                          value: selectedFilter,

                          items: const [
                            DropdownMenuItem(
                              value: "Semua",
                              child: Text("Semua"),
                            ),

                            DropdownMenuItem(
                              value: "Barang",
                              child: Text("Barang"),
                            ),

                            DropdownMenuItem(
                              value: "Digital",
                              child: Text("Digital"),
                            ),
                          ],

                          onChanged: (value) {
                            setState(() {
                              selectedFilter = value!;
                            });
                          },
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // FILTER TANGGAL
                Row(
                  children: [
                    Expanded(child: filterButton("Semua")),

                    const SizedBox(width: 10),

                    Expanded(child: filterButton("Hari Ini")),

                    const SizedBox(width: 10),

                    Expanded(child: filterButton("Kemarin")),

                    const SizedBox(width: 10),

                    Expanded(child: filterButton("7 Hari")),
                  ],
                ),
              ],
            ),
          ),

          // LIST
          Expanded(
            child: filteredTransactions.isEmpty
                ? const Center(
                    child: Text(
                      "Belum ada transaksi 🧾",

                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 18),

                    itemCount: filteredTransactions.length,

                    itemBuilder: (context, index) {
                      final item = filteredTransactions[index];

                      bool isDigital = item['type'] == "Digital";

                      return transactionCard(
                        transaction: item,

                        icon: isDigital
                            ? Icons.account_balance_wallet
                            : Icons.shopping_cart_checkout,

                        title: item['title'] ?? '-',

                        subtitle: "${item['method']} • ${item['date']}",

                        amount: "Rp ${item['amount']}",

                        color: isDigital
                            ? const Color(0xff16A34A)
                            : const Color(0xff2563EB),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // FILTER BUTTON
  Widget filterButton(String label) {
    bool active = selectedDateFilter == label;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedDateFilter = label;
        });
      },

      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),

        decoration: BoxDecoration(
          color: active ? const Color(0xff1E3A8A) : Colors.white,

          borderRadius: BorderRadius.circular(14),
        ),

        child: Center(
          child: Text(
            label,

            style: TextStyle(
              color: active ? Colors.white : Colors.grey,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }

  Widget transactionCard({
    required Map<String, dynamic> transaction,
    required IconData icon,
    required String title,
    required String subtitle,
    required String amount,
    required Color color,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,

          MaterialPageRoute(
            builder: (_) => TransactionDetailPage(transaction: transaction),
          ),
        );
      },

      child: Container(
        margin: const EdgeInsets.only(bottom: 14),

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
                color: color.withOpacity(0.12),

                borderRadius: BorderRadius.circular(16),
              ),

              child: Icon(icon, color: color),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    title,

                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(subtitle, style: const TextStyle(color: Colors.grey)),
                ],
              ),
            ),

            Text(
              amount,

              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
