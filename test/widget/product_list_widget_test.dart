import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mini_shop_app/features/products/domain/entities/product.dart';
import 'package:mini_shop_app/features/products/presentation/widgets/product_card.dart';

void main() {
  testWidgets('Product card renders title and discounted price', (
    WidgetTester tester,
  ) async {
    const product = Product(
      id: 1,
      title: 'Test Phone',
      description: 'Test',
      category: 'phones',
      price: 100,
      discountPercentage: 10,
      rating: 4.5,
      stock: 5,
      tags: [],
      brand: 'Test',
      sku: 'sku',
      weight: 1,
      dimensions: ProductDimensions(width: 1, height: 1, depth: 1),
      warrantyInformation: '',
      shippingInformation: '',
      availabilityStatus: 'In Stock',
      reviews: [],
      returnPolicy: '',
      minimumOrderQuantity: 1,
      thumbnail: 'https://example.com/image.png',
      images: [],
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(body: ProductCard(product: product)),
        ),
      ),
    );

    expect(find.text('Test Phone'), findsOneWidget);
    expect(find.text('\$90.00'), findsOneWidget);
  });
}
