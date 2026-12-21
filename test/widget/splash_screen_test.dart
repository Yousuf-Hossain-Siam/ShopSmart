import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mini_shop_app/app/splash_screen.dart';

void main() {
  testWidgets('splash shows ShopSmart branding and loading indicator', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: SplashScreen())),
    );

    expect(find.bySemanticsLabel('ShopSmart'), findsOneWidget);
    expect(find.text('Shop More. Live Better.'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
