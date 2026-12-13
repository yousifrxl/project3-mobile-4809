import 'package:flutter_test/flutter_test.dart';

import 'package:project3_mobile_4809/main.dart';

void main() {
  test('Product.fromJson reads title, price and thumbnail', () {
    var product = Product.fromJson({
      'title': 'Essence Mascara',
      'price': 9.99,
      'thumbnail': 'https://example.com/mascara.png',
    });

    expect(product.title, 'Essence Mascara');
    expect(product.price, 9.99);
    expect(product.thumbnail, 'https://example.com/mascara.png');
  });
}
