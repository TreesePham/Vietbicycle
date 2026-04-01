import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vietmotor_mobile/app.dart';

void main() {
  testWidgets('VietMotor app boots', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: VietMotorApp()));
    expect(find.byType(VietMotorApp), findsOneWidget);
  });
}
