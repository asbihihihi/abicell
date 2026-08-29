import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import 'product_page.dart';
import 'cashier_page.dart';
import 'digital_transaction_page.dart';
import 'history_page.dart';

void main() {
  runApp(const AbicellApp());
}

class AbicellApp extends StatelessWidget {
  const AbicellApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ABICELL',

      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xfff5f7fb),
        fontFamily: 'Roboto',
      ),

      home: const DashboardPage(),
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;

  String selectedHistory = "Semua";

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              // HEADER
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,

                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Text(
                        "ABICELL",

                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,

                          color: Color(0xff0F172A),
                        ),
                      ),

                      SizedBox(height: 4),

                      Text(
                        "Pengelolaan Produk dan Kasir",

                        style: TextStyle(color: Colors.grey, fontSize: 15),
                      ),
                    ],
                  ),

                  Container(
                    padding: const EdgeInsets.all(12),

                    decoration: BoxDecoration(
                      color: Colors.white,

                      borderRadius: BorderRadius.circular(18),

                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),

                    child: const Icon(
                      Icons.notifications_none,
                      color: Color(0xff1E3A8A),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // GREETING
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),

                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),

                  gradient: const LinearGradient(
                    colors: [Color(0xff1E3A8A), Color(0xff2563EB)],
                  ),

                  boxShadow: const [
                    BoxShadow(
                      color: Color(0xffBFDBFE),
                      blurRadius: 20,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),

                child: const Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white24,

                      child: Icon(
                        Icons.storefront,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),

                    SizedBox(width: 16),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          Text(
                            "Halo Pak Ansori 👋",

                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 23,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          SizedBox(height: 6),

                          Text(
                            "Kelola warung jadi lebih mudah",

                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // KASIR BUTTON
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CashierPage()),
                  );
                },

                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),

                  decoration: BoxDecoration(
                    color: Colors.white,

                    borderRadius: BorderRadius.circular(28),

                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),

                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(18),

                        decoration: BoxDecoration(
                          color: const Color(0xff1E3A8A),

                          borderRadius: BorderRadius.circular(22),
                        ),

                        child: const Icon(
                          Icons.point_of_sale,
                          color: Colors.white,
                          size: 42,
                        ),
                      ),

                      const SizedBox(width: 18),

                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            Text(
                              "Kasir Baru",

                              style: TextStyle(
                                fontSize: 27,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            SizedBox(height: 4),

                            Text(
                              "Mulai transaksi dengan cepat",

                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const Icon(Icons.arrow_forward_ios, color: Colors.grey),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // LABA HARI INI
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
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    const Text(
                      "Laba Hari Ini",

                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      "Rp 325.000",

                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 38,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 28),

                    SizedBox(
                      height: 180,

                      child: LineChart(
                        LineChartData(
                          minX: 0,
                          maxX: 6,

                          minY: 0,
                          maxY: 100,

                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,

                            getDrawingHorizontalLine: (value) {
                              return FlLine(
                                color: Colors.white12,
                                strokeWidth: 1,
                              );
                            },
                          ),

                          borderData: FlBorderData(show: false),

                          titlesData: FlTitlesData(
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),

                            rightTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),

                            topTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),

                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,

                                getTitlesWidget: (value, meta) {
                                  const style = TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  );

                                  switch (value.toInt()) {
                                    case 0:
                                      return const Text("Sen", style: style);

                                    case 1:
                                      return const Text("Sel", style: style);

                                    case 2:
                                      return const Text("Rab", style: style);

                                    case 3:
                                      return const Text("Kam", style: style);

                                    case 4:
                                      return const Text("Jum", style: style);

                                    case 5:
                                      return const Text("Sab", style: style);

                                    case 6:
                                      return const Text("Min", style: style);
                                  }

                                  return const Text("");
                                },
                              ),
                            ),
                          ),

                          lineBarsData: [
                            LineChartBarData(
                              spots: const [
                                FlSpot(0, 20),
                                FlSpot(1, 45),
                                FlSpot(2, 35),
                                FlSpot(3, 70),
                                FlSpot(4, 55),
                                FlSpot(5, 90),
                                FlSpot(6, 75),
                              ],

                              isCurved: true,

                              color: Colors.white,

                              barWidth: 4,

                              dotData: FlDotData(show: true),

                              belowBarData: BarAreaData(
                                show: true,

                                color: Colors.white.withOpacity(0.15),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // FILTER RIWAYAT
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,

                children: [
                  const Text(
                    "Riwayat Transaksi",

                    style: TextStyle(
                      fontSize: 23,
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
                        value: selectedHistory,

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
                            selectedHistory = value!;
                          });
                        },
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // RIWAYAT BARANG
              if (selectedHistory == "Semua" || selectedHistory == "Barang")
                transactionCard(
                  icon: Icons.shopping_cart_checkout,
                  title: "Pembelian Indomie",
                  subtitle: "Cash • 10:24 WIB",
                  amount: "- Rp 45.000",
                  color: const Color(0xff2563EB),
                ),

              if (selectedHistory == "Semua" || selectedHistory == "Barang")
                transactionCard(
                  icon: Icons.point_of_sale,
                  title: "Pembelian Kopi ABC",
                  subtitle: "QRIS • 11:10 WIB",
                  amount: "- Rp 23.000",
                  color: const Color(0xff2563EB),
                ),

              // RIWAYAT DIGITAL
              if (selectedHistory == "Semua" || selectedHistory == "Digital")
                transactionCard(
                  icon: Icons.account_balance,
                  title: "Tarik Tunai BRI",
                  subtitle: "Admin Rp 5.000",
                  amount: "+ Rp 500.000",
                  color: const Color(0xff16A34A),
                ),

              if (selectedHistory == "Semua" || selectedHistory == "Digital")
                transactionCard(
                  icon: Icons.phone_android,
                  title: "Top Up DANA",
                  subtitle: "Digital Service",
                  amount: "+ Rp 100.000",
                  color: const Color(0xff16A34A),
                ),

              const SizedBox(height: 28),

              // STOK MENIPIS
              const Text(
                "Stok Menipis",

                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: Color(0xff0F172A),
                ),
              ),

              const SizedBox(height: 16),

              modernStockCard("Nabati Wafer", "Sisa 3 pcs"),

              modernStockCard("Kopi ABC", "Sisa 2 pcs"),

              modernStockCard("Terigu", "Sisa 1 pcs"),

              const SizedBox(height: 100),
            ],
          ),
        ),
      ),

      // FLOATING DIGITAL BUTTON ✨
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xff1E3A8A),

        elevation: 8,

        onPressed: () {
          Navigator.push(
            context,

            MaterialPageRoute(builder: (_) => const DigitalTransactionPage()),
          );
        },

        child: const Icon(
          Icons.account_balance_wallet,
          color: Colors.white,
          size: 30,
        ),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),

        notchMargin: 8,

        child: SizedBox(
          height: 75,

          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,

            children: [
              navItem(Icons.home_rounded, "Home", _selectedIndex == 0, () {
                _onItemTapped(0);
              }),

              navItem(
                Icons.inventory_2_outlined,
                "Produk",
                _selectedIndex == 1,

                () {
                  _onItemTapped(1);

                  Navigator.push(
                    context,

                    MaterialPageRoute(builder: (_) => const ProductPage()),
                  );
                },
              ),

              const SizedBox(width: 40),

              navItem(Icons.receipt_long, "Riwayat", _selectedIndex == 2, () {
                _onItemTapped(2);

                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HistoryPage()),
                );
              }),

              navItem(Icons.settings, "Setting", _selectedIndex == 3, () {
                _onItemTapped(3);
              }),
            ],
          ),
        ),
      ),
    );
  }

  // TRANSACTION CARD
  Widget transactionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String amount,
    required Color color,
  }) {
    return Container(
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
    );
  }

  // STOCK CARD
  Widget modernStockCard(String title, String stock) {
    return Container(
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,

        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),

                decoration: BoxDecoration(
                  color: const Color(0xffFEE2E2),

                  borderRadius: BorderRadius.circular(14),
                ),

                child: const Icon(
                  Icons.warning_amber_rounded,

                  color: Color(0xffDC2626),
                ),
              ),

              const SizedBox(width: 14),

              Text(
                title,

                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: Color(0xff0F172A),
                ),
              ),
            ],
          ),

          Text(
            stock,

            style: const TextStyle(
              color: Color(0xffDC2626),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // NAV ITEM
  Widget navItem(IconData icon, String label, bool active, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,

      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,

        children: [
          Icon(icon, color: active ? const Color(0xff1E3A8A) : Colors.grey),

          const SizedBox(height: 4),

          Text(
            label,

            style: TextStyle(
              color: active ? const Color(0xff1E3A8A) : Colors.grey,

              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
