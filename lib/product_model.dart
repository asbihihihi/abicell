class Product {
  final int? id;
  final String name;
  final String barcode;
  final String description;
  final String unit;
  final int stock;
  final int buyPrice;
  final int sellPrice;

  Product({
    this.id,
    required this.name,
    required this.barcode,
    required this.description,
    required this.unit,
    required this.stock,
    required this.buyPrice,
    required this.sellPrice,
  });

  // 1. FUNGSI INI YANG DIUTAMAKAN (Untuk mengubah data Map dari Database SQLite menjadi Objek Product)
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as int?,
      name: json['name'] as String? ?? '',
      barcode: json['barcode'] as String? ?? '',
      description: json['description'] as String? ?? '',
      unit: json['unit'] as String? ?? '',
      stock: json['stock'] as int? ?? 0,
      buyPrice: json['buyPrice'] as int? ?? 0,
      sellPrice: json['sellPrice'] as int? ?? 0,
    );
  }

  // 2. FUNGSI TAMBAHAN (Untuk mengubah Objek Product menjadi Map saat disimpan/di-update ke Database)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'barcode': barcode,
      'description': description,
      'unit': unit,
      'stock': stock,
      'buyPrice': buyPrice,
      'sellPrice': sellPrice,
    };
  }
}

class CartItem {
  final Product product;
  final int quantity;

  const CartItem({required this.product, required this.quantity});

  int get subtotal => product.sellPrice * quantity;
}
