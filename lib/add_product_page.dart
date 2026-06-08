import 'package:flutter/material.dart';
import 'product_model.dart';
import 'database_helper.dart';
import 'barcode_scanner_page.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class AddProductPage extends StatefulWidget {
  const AddProductPage({super.key});

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  // Controller untuk menangkap inputan dari form teks field
  final nameController = TextEditingController();
  final barcodeController = TextEditingController();
  final descriptionController = TextEditingController();
  final unitController = TextEditingController(text: 'pcs');
  final stockController = TextEditingController();
  final buyPriceController = TextEditingController();
  final sellPriceController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    barcodeController.dispose();
    descriptionController.dispose();
    unitController.dispose();
    stockController.dispose();
    buyPriceController.dispose();
    sellPriceController.dispose();
    super.dispose();
  }

  // =========================
  // 🌍 OPENFOODFACTS API
  // =========================
  Future<Map<String, String>?> fetchFromOpenFoodFacts(String barcode) async {
    final url = 'https://world.openfoodfacts.org/api/v0/product/$barcode.json';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['status'] == 1) {
          final product = data['product'];

          return {
            "name": product['product_name'] ?? '',
            "brand": product['brands'] ?? '',
          };
        }
      }
    } catch (e) {
      debugPrint("API error: $e");
    }

    return null;
  }

  // =========================
  // 🧠 BARCODE SMART FETCH
  // =========================
  Future<void> fetchProductFromBarcode(String code) async {
    // 1. CEK DATABASE LOKAL
    final localProduct = await DatabaseHelper.instance.getProductByBarcode(
      code,
    );

    if (localProduct != null) {
      setState(() {
        nameController.text = localProduct.name;
        barcodeController.text = localProduct.barcode;
        descriptionController.text = localProduct.description;
        unitController.text = localProduct.unit;
        stockController.text = localProduct.stock.toString();
        buyPriceController.text = localProduct.buyPrice.toString();
        sellPriceController.text = localProduct.sellPrice.toString();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Produk ditemukan di database lokal!"),
          backgroundColor: Colors.green,
        ),
      );

      return;
    }

    // 2. CEK API OPENFOODFACTS
    final apiProduct = await fetchFromOpenFoodFacts(code);

    if (apiProduct != null && apiProduct["name"]!.isNotEmpty) {
      setState(() {
        nameController.text = apiProduct["name"]!;
        descriptionController.text = "Brand: ${apiProduct["brand"] ?? "-"}";
        barcodeController.text = code;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Produk ditemukan dari OpenFoodFacts!"),
          backgroundColor: Colors.blue,
        ),
      );

      return;
    }

    // 3. FALLBACK MANUAL
    setState(() {
      barcodeController.text = code;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Produk tidak ditemukan, isi manual ya"),
        backgroundColor: Colors.orange,
      ),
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
        iconTheme: const IconThemeData(color: Color(0xff0F172A)),
        title: const Text(
          "Tambah Produk Baru",
          style: TextStyle(
            color: Color(0xff0F172A),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                    ),
                  ],
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildTextField(
                      "Nama Produk",
                      nameController,
                      Icons.shopping_bag_outlined,
                      TextInputType.text,
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      "Kode Barcode",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xff475569),
                        fontSize: 13,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: const Color(0xffF8FAFC),
                              border: Border.all(
                                color: const Color(0xffE2E8F0),
                              ),
                              borderRadius: BorderRadius.circular(14),
                            ),

                            child: TextField(
                              controller: barcodeController,
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                hintText: "Scan / Masukkan Barcode...",
                                hintStyle: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 14,
                                ),
                                icon: Icon(
                                  Icons.qr_code_scanner,
                                  color: Color(0xff1E3A8A),
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 10),

                        InkWell(
                          onTap: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const BarcodeScannerPage(),
                              ),
                            );

                            if (result != null) {
                              await fetchProductFromBarcode(result);
                            }
                          },

                          borderRadius: BorderRadius.circular(14),

                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xff1E3A8A),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    buildTextField(
                      "Deskripsi Produk",
                      descriptionController,
                      Icons.description_outlined,
                      TextInputType.text,
                    ),

                    const SizedBox(height: 16),

                    buildTextField(
                      "Satuan Unit (cth: pcs, renteng, box)",
                      unitController,
                      Icons.g_translate_outlined,
                      TextInputType.text,
                    ),

                    const SizedBox(height: 16),

                    buildTextField(
                      "Jumlah Stok Awal",
                      stockController,
                      Icons.layers_outlined,
                      TextInputType.number,
                    ),

                    const SizedBox(height: 16),

                    buildTextField(
                      "Harga Beli (Modal)",
                      buyPriceController,
                      Icons.monetization_on_outlined,
                      TextInputType.number,
                    ),

                    const SizedBox(height: 16),

                    buildTextField(
                      "Harga Jual",
                      sellPriceController,
                      Icons.payments_outlined,
                      TextInputType.number,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff1E3A8A),
                  minimumSize: const Size(double.infinity, 54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 2,
                ),

                onPressed: () async {
                  if (nameController.text.trim().isEmpty ||
                      barcodeController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          "Nama Produk dan Barcode tidak boleh kosong!",
                        ),
                        backgroundColor: Colors.redAccent,
                      ),
                    );
                    return;
                  }

                  final newProduct = Product(
                    name: nameController.text.trim(),
                    barcode: barcodeController.text.trim(),
                    description: descriptionController.text.trim(),
                    unit: unitController.text.trim().isEmpty
                        ? 'pcs'
                        : unitController.text.trim(),
                    stock: int.tryParse(stockController.text) ?? 0,
                    buyPrice: int.tryParse(buyPriceController.text) ?? 0,
                    sellPrice: int.tryParse(sellPriceController.text) ?? 0,
                  );

                  try {
                    await DatabaseHelper.instance.insertProduct(newProduct);

                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Produk Berhasil Disimpan!"),
                          backgroundColor: Colors.green,
                        ),
                      );

                      Navigator.pop(context);
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("Gagal menyimpan: $e"),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                },

                child: const Text(
                  "Simpan Produk Ke Toko",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildTextField(
    String label,
    TextEditingController controller,
    IconData icon,
    TextInputType type,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Color(0xff475569),
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: const Color(0xffF8FAFC),
            border: Border.all(color: const Color(0xffE2E8F0)),
            borderRadius: BorderRadius.circular(14),
          ),
          child: TextField(
            controller: controller,
            keyboardType: type,
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: "Masukkan $label...",
              hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
              icon: Icon(icon, color: const Color(0xff1E3A8A), size: 20),
            ),
          ),
        ),
      ],
    );
  }
}
