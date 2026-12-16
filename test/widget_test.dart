import 'package:flutter_test/flutter_test.dart';

import 'package:staymate/main.dart';

void main() {
  testWidgets('Welcome screen is the home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const StayMateApp());

    expect(find.text('StayMate'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
  });
}
