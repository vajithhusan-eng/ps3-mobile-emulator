import 'package:flutter_test/flutter_test.dart';
import 'package:ps3_mobile_emulator/main.dart';

void main() {
  testWidgets('App renders honest title', (WidgetTester tester) async {
    await tester.pumpWidget(const Ps3MobileApp());
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('PS3 Mobile'), findsWidgets);
  });
}
