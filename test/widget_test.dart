import 'package:flutter_test/flutter_test.dart';
import 'package:modul_6_car_rental/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const CarRentalApp());
    expect(find.byType(CarRentalApp), findsOneWidget);
  });
}
