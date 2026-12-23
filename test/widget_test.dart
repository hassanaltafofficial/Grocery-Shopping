import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:grocery_shopping_app/main.dart';

void main() {
  testWidgets('add-on selections update the order total', (tester) async {
    await tester.pumpWidget(const GroceryApp());
    await tester.pump();

    String total() =>
        tester.widget<Text>(find.byKey(const ValueKey('order-total'))).data!;

    expect(total(), '\$4.99');

    final checkboxes = find.byType(Checkbox);
    await tester.ensureVisible(checkboxes.first);
    await tester.tap(checkboxes.first);
    await tester.pump();
    expect(total(), '\$7.49');

    await tester.ensureVisible(checkboxes.last);
    await tester.tap(checkboxes.last);
    await tester.pump();
    expect(total(), '\$8.99');
  });
}
