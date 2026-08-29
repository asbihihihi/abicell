// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:abicell/product_model.dart';

void main() {
  test('subtotal cart menggunakan nominal integer', () {
    final product = Product(
      id: 1,
      name: 'Indomie',
      barcode: '899',
      description: '',
      unit: 'pcs',
      stock: 10,
      buyPrice: 2000,
      sellPrice: 3000,
    );

    expect(CartItem(product: product, quantity: 3).subtotal, 9000);
  });
}
