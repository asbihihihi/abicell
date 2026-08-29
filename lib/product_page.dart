import 'package:flutter/material.dart';
import 'add_product_page.dart';
import 'product_model.dart';
import 'database_helper.dart'; // Import DatabaseHelper proyekmu

class ProductPage extends StatefulWidget {
  const ProductPage({super.key});

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  final searchController = TextEditingController();
  List<Product> products = [];
  List<Product> filteredProducts = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    refreshData(); // Mengambil data langsung dari database saat halaman dibuka
  }

  // Fungsi untuk mengambil data terbaru dari Database SQLite
  Future<void> refreshData() async {
    setState(() => isLoading = true);

    try {
      // 1. Panggil fungsi dari database helper kamu
      final data = await DatabaseHelper.instance.readAllProducts();

      setState(() {
        products = data;
        filteredProducts = products;
        isLoading = false; // Matikan loading jika sukses
      });
    } catch (e) {
      // Jika ada error internal, matikan loading agar tidak buffering terus dan cetak log errornya
      setState(() => isLoading = false);
      debugPrint("Error saat memuat database: $e");
    }
  }

  void searchProduct(String value) {
    setState(() {
      filteredProducts = products.where((product) {
        return product.name.toLowerCase().contains(value.toLowerCase());
      }).toList();
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void editProduct(Product product) {
    final stockController = TextEditingController(
      text: product.stock.toString(),
    );
    final buyPriceController = TextEditingController(
      text: product.buyPrice.toString(),
    );
    final sellPriceController = TextEditingController(
      text: product.sellPrice.toString(),
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text("Edit Produk"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: stockController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Jumlah Stok"),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: buyPriceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Harga Beli"),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: sellPriceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Harga Jual"),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff1E3A8A),
              ),
              onPressed: () async {
                final stock = int.tryParse(stockController.text);
                final buyPrice = int.tryParse(buyPriceController.text);
                final sellPrice = int.tryParse(sellPriceController.text);
                if (stock == null ||
                    buyPrice == null ||
                    sellPrice == null ||
                    stock < 0 ||
                    buyPrice < 0 ||
                    sellPrice < 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Masukkan nominal dan stok yang valid.'),
                    ),
                  );
                  return;
                }
                final updatedProduct = Product(
                  id: product.id,
                  name: product.name,
                  barcode: product.barcode,
                  description: product.description,
                  unit: product.unit,
                  stock: stock,
                  buyPrice: buyPrice,
                  sellPrice: sellPrice,
                );

                // Simpan secara PERMANEN ke Database SQLite
                await DatabaseHelper.instance.updateProduct(updatedProduct);

                if (context.mounted) {
                  Navigator.pop(context);
                }

                // Ambil data terbaru secara permanen dari database
                refreshData();
              },
              child: const Text(
                "Simpan",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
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
          "Produk",
          style: TextStyle(
            color: Color(0xff0F172A),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: TextField(
                controller: searchController,
                onChanged: searchProduct,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: "Cari produk...",
                  icon: Icon(Icons.search, color: Color(0xff1E3A8A)),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xff1E3A8A), Color(0xff2563EB)],
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.inventory_2,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Total Produk",
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "${filteredProducts.length} Produk",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filteredProducts.isEmpty
                  ? const Center(
                      child: Text(
                        "Produk tidak ditemukan 😭",
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                    )
                  : ListView.builder(
                      itemCount: filteredProducts.length,
                      itemBuilder: (context, index) {
                        final product = filteredProducts[index];
                        final profit = product.sellPrice - product.buyPrice;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 18),
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: const Color(0xffDBEAFE),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: const Icon(
                                      Icons.inventory_2_outlined,
                                      color: Color(0xff1E3A8A),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          product.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          '${product.stock} ${product.unit}',
                                          style: const TextStyle(
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () => editProduct(product),
                                    icon: const Icon(
                                      Icons.edit,
                                      color: Color(0xff2563EB),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  infoCard(
                                    "Beli",
                                    "Rp ${product.buyPrice}",
                                    Colors.orange,
                                  ),
                                  infoCard(
                                    "Jual",
                                    "Rp ${product.sellPrice}",
                                    Colors.green,
                                  ),
                                  infoCard("Profit", "Rp $profit", Colors.blue),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xff1E3A8A),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddProductPage()),
          );
          refreshData(); // Refresh list otomatis dari database setelah tambah data baru
        },
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          "Tambah Produk",
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  static Widget infoCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(title, style: TextStyle(color: color, fontSize: 12)),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
