import 'package:flutter_demo/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('CrediLens AI boots to SplashScreen and navigates to Onboarding',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('CrediLens AI'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Instant AI Loan Eligibility'), findsOneWidget);
  });
}
