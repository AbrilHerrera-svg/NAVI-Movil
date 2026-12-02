import 'package:flutter_test/flutter_test.dart';
import 'package:navi/main.dart';

void main() {
  testWidgets('La app arranca y muestra el splash', (WidgetTester tester) async {
    await tester.pumpWidget(const NaviApp());

    expect(find.text('NAVI'), findsOneWidget);

    // Espera a que termine el temporizador del splash.
    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pumpAndSettle();
  });
}