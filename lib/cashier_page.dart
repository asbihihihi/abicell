import 'package:flutter/material.dart';
import 'product_model.dart';
import 'payment_page.dart';
import 'barcode_scanner_page.dart';
import 'database_helper.dart';

class CashierPage extends StatefulWidget {
  const CashierPage({super.key});

  @override
  State<CashierPage> createState() => _CashierPageState();
}

class _CashierPageState extends State<CashierPage> {
  final TextEditingController searchC = TextEditingController();
  List<Product> filteredProducts = [];
  List<Product> products = [];
  Map<String, Map<String, dynamic>> cart = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  Future<void> loadProducts() async {
    try {
      final data = await DatabaseHelper.instance.readAllProducts();
      if (!mounted) return;
      setState(() {
        products = data;
        filteredProducts = _filterProducts(searchC.text);
        isLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => isLoading = false);
    }
  }

  List<Product> _filterProducts(String keyword) {
    final query = keyword.trim().toLowerCase();
    if (query.isEmpty) return List<Product>.from(products);
    return products.where((product) {
      return product.name.toLowerCase().contains(query) ||
          product.barcode.toLowerCase().contains(query);
    }).toList();
  }

  // =========================
  // SEARCH MANUAL
  // =========================
  void searchProduct(String keyword) {
    setState(() {
      filteredProducts = _filterProducts(keyword);
    });
  }

  // =========================
  // SCAN HANDLER
  // =========================
  Future<void> handleScan(String barcode) async {
    if (barcode.trim().isEmpty) {
      showSnackBar('Barcode kosong', Colors.orange);
      return;
    }
    await loadProducts();
    try {
      final product = products.firstWhere((p) => p.barcode == barcode.trim());

      addToCart(product);

      showSnackBar("✔ ${product.name} ditambahkan", Colors.green);
    } catch (e) {
      showSnackBar(
        "Produk tidak ditemukan (input manual mungkin perlu)",
        Colors.orange,
      );
    }
  }

  int totalPrice() {
    int total = 0;
    cart.forEach((key, value) {
      final Product product = value['product'];
      final int qty = value['qty'];
      total += product.sellPrice * qty;
    });
    return total;
  }

  int qtyInCart(Product product) {
    if (cart.containsKey(product.barcode)) {
      return cart[product.barcode]!['qty'];
    }
    return 0;
  }

  void addToCart(Product product) {
    if (product.stock <= 0) {
      showSnackBar("Stok produk habis", Colors.red);
      return;
    }

    int currentQty = qtyInCart(product);

    if (currentQty >= product.stock) {
      showSnackBar("Stok tidak mencukupi", Colors.orange);
      return;
    }

    setState(() {
      if (cart.containsKey(product.barcode)) {
        cart[product.barcode]!['qty'] += 1;
      } else {
        cart[product.barcode] = {'product': product, 'qty': 1};
      }
    });
  }

  void removeFromCart(Product product) {
    if (!cart.containsKey(product.barcode)) return;

    setState(() {
      if (cart[product.barcode]!['qty'] > 1) {
        cart[product.barcode]!['qty'] -= 1;
      } else {
        cart.remove(product.barcode);
      }
    });
  }

  void deleteItemFromCart(String barcode) {
    setState(() {
      cart.remove(barcode);
    });
  }

  void showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  List<CartItem> getCartItems() {
    return cart.values
        .map(
          (value) => CartItem(
            product: value['product'] as Product,
            quantity: value['qty'] as int,
          ),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final cartItems = cart.values.toList();

    return Scaffold(
      backgroundColor: const Color(0xfff5f7fb),

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Kasir Baru",
          style: TextStyle(
            color: Color(0xff0F172A),
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xff0F172A)),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // =========================
            // 🔍 SCAN BARCODE (ATAS)
            // =========================
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(Icons.qr_code_scanner, color: Color(0xff1E3A8A)),

                  const SizedBox(width: 10),

                  const Expanded(
                    child: Text(
                      "Scan barcode cepat",
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),

                  InkWell(
                    onTap: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const BarcodeScannerPage(),
                        ),
                      );

                      if (result != null) {
                        await handleScan(result);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xff1E3A8A),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.camera_alt, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // =========================
            // 🔎 SEARCH MANUAL (Bawah scan)
            // =========================
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: searchC,
                      onChanged: searchProduct,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: "Cari produk manual...",
                        icon: Icon(Icons.search, color: Color(0xff1E3A8A)),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // =========================
            // LIST PRODUK
            // =========================
            Expanded(
              flex: 3,
              child: ListView.builder(
                itemCount: filteredProducts.length,
                itemBuilder: (context, index) {
                  final product = filteredProducts[index];
                  int qty = qtyInCart(product);

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.inventory_2_outlined,
                          color: Color(0xff1E3A8A),
                        ),

                        const SizedBox(width: 14),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              Text(
                                "Rp ${product.sellPrice}",
                                style: const TextStyle(color: Colors.green),
                              ),

                              Text(
                                "Stok: ${product.stock}",
                                style: const TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        ),

                        Row(
                          children: [
                            IconButton(
                              onPressed: qty <= 0
                                  ? null
                                  : () => removeFromCart(product),
                              icon: const Icon(Icons.remove),
                            ),

                            Text("$qty"),

                            IconButton(
                              onPressed: () => addToCart(product),
                              icon: const Icon(Icons.add),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // =========================
            // KERANJANG + BAYAR
            // =========================
            Expanded(
              flex: 2,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Keranjang",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),

                    const SizedBox(height: 10),

                    Expanded(
                      child: cart.isEmpty
                          ? const Center(child: Text("Kosong"))
                          : ListView.builder(
                              itemCount: cartItems.length,
                              itemBuilder: (context, index) {
                                final item = cartItems[index]['product'];
                                final qty = cartItems[index]['qty'];

                                return Row(
                                  children: [
                                    Expanded(child: Text(item.name)),
                                    Text("x$qty"),
                                    IconButton(
                                      onPressed: () =>
                                          deleteItemFromCart(item.barcode),
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                    ),

                    const Divider(),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Total: Rp ${totalPrice()}"),

                        ElevatedButton(
                          onPressed: cart.isEmpty
                              ? null
                              : () async {
                                  final completed = await Navigator.push<bool>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => PaymentPage(
                                        cartItems: getCartItems(),
                                      ),
                                    ),
                                  );
                                  if (completed == true && mounted) {
                                    setState(cart.clear);
                                    await loadProducts();
                                  }
                                },
                          child: const Text("Bayar"),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
