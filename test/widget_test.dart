import 'package:flutter_test/flutter_test.dart';
import 'package:campus_pulse/main.dart';

void main() {
  testWidgets('Campus Pulse renders Splash then Login screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const CampusPulseApp());
    expect(find.text('Campus Pulse'), findsOneWidget);
    expect(find.text('UiTM Event & Merit Finder'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Sign In'), findsOneWidget);
  });
}
