import 'package:flutter/material.dart';
import 'product_model.dart';
import 'receipt_page.dart';
import 'database_helper.dart';

class PaymentPage extends StatefulWidget {
  final List<Product> cart;

  const PaymentPage({super.key, required this.cart});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final TextEditingController cashController = TextEditingController();
  final TextEditingController customerController = TextEditingController();

  int totalBill = 0;
  int change = 0;
  bool isSubmitting = false;

  final String paymentMethod = "Cash";

  Map<Product, int> groupedCart = {};

  @override
  void initState() {
    super.initState();
    calculateTotal();
    groupCartItems();
  }

  void calculateTotal() {
    for (var product in widget.cart) {
      totalBill += product.sellPrice;
    }
  }

  void groupCartItems() {
    for (var product in widget.cart) {
      var existingProduct = groupedCart.keys.firstWhere(
        (p) => p.barcode == product.barcode,
        orElse: () => product,
      );

      if (groupedCart.containsKey(existingProduct)) {
        groupedCart[existingProduct] = groupedCart[existingProduct]! + 1;
      } else {
        groupedCart[product] = 1;
      }
    }
  }

  void calculateChange(String value) {
    if (value.isEmpty) {
      setState(() => change = 0);
      return;
    }

    int cashReceived = int.tryParse(value) ?? 0;

    setState(() {
      change = cashReceived - totalBill;
    });
  }

  void quickCash(int amount) {
    cashController.text = amount.toString();
    calculateChange(amount.toString());
  }

  @override
  void dispose() {
    cashController.dispose();
    customerController.dispose();
    super.dispose();
  }

  Future<void> completeSale() async {
    final paidAmount = int.tryParse(cashController.text.trim()) ?? 0;
    if (paidAmount < totalBill) return;

    setState(() => isSubmitting = true);
    try {
      final items = groupedCart.entries
          .map((entry) => CartItem(product: entry.key, quantity: entry.value))
          .toList();
      await DatabaseHelper.instance.completeCashSale(
        items: items,
        totalAmount: totalBill,
        paidAmount: paidAmount,
        customer: customerController.text,
      );
      if (!mounted) return;
      final completed = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => ReceiptPage(
            cartItems: items
                .map(
                  (item) => {
                    'id': item.product.id,
                    'name': item.product.name,
                    'sellPrice': item.product.sellPrice,
                    'quantity': item.quantity,
                  },
                )
                .toList(),
            totalAmount: totalBill,
            moneyPaid: paidAmount,
            changeAmount: paidAmount - totalBill,
            customerName: customerController.text,
            paymentMethod: paymentMethod,
          ),
        ),
      );
      if (completed == true && mounted) Navigator.pop(context, true);
    } on SaleException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message), backgroundColor: Colors.red),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Transaksi gagal disimpan.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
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
          "Pembayaran",
          style: TextStyle(
            color: Color(0xff0F172A),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // TOTAL
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xff1E3A8A), Color(0xff2563EB)],
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Text(
                      "Total Rp $totalBill",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // CUSTOMER
                  const Text(
                    "Nama Customer",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: customerController,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: "Nama customer",
                    ),
                  ),

                  const SizedBox(height: 16),

                  // PAYMENT METHOD
                  const Text(
                    "Metode Pembayaran",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),

                  const Text(
                    'Cash',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),

                  const SizedBox(height: 20),

                  // CASH INPUT ONLY CASH
                  ...[
                    TextField(
                      controller: cashController,
                      keyboardType: TextInputType.number,
                      onChanged: calculateChange,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        prefixText: "Rp ",
                        hintText: "Uang diterima",
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      change >= 0
                          ? "Kembalian: Rp $change"
                          : "Kurang: Rp ${change.abs()}",
                      style: TextStyle(
                        color: change >= 0 ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // BUTTON
          Container(
            padding: const EdgeInsets.all(20),
            color: Colors.white,
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed:
                    isSubmitting || cashController.text.isEmpty || change < 0
                    ? null
                    : completeSale,
                child: Text(
                  isSubmitting ? 'Menyimpan...' : 'Selesaikan Transaksi',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
