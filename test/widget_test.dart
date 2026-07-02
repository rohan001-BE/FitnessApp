import 'package:flutter_test/flutter_test.dart';
import 'package:fitnessapp/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    // We provide a dummy initialRoute for testing
    await tester.pumpWidget(const FitnessApp(initialRoute: '/login'));

    // Verify that login screen is shown.
    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Login'), findsWidgets);
  });
}
