import 'package:flutter_test/flutter_test.dart';
import 'package:playconnect/app.dart';

void main() {
  testWidgets('PlayConnect root app navigation and branding test', (
    WidgetTester tester,
  ) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const PlayConnectApp());
    await tester.pumpAndSettle();

    // Verify app branding & hero header
    expect(find.text('PlayConnect'), findsOneWidget);
    expect(find.text('Find your game.\nFind your team.'), findsOneWidget);

    // Verify 4 bottom navigation items exist
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Turfs'), findsOneWidget);
    expect(find.text('Matches'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    // Tap on 'Turfs' tab
    await tester.tap(find.text('Turfs'));
    await tester.pumpAndSettle();

    // Verify Turfs screen loaded
    expect(find.text('Turf Discovery'), findsOneWidget);

    // Tap on 'Matches' tab
    await tester.tap(find.text('Matches'));
    await tester.pumpAndSettle();

    // Verify Matches screen loaded
    expect(find.text('Player Matchmaking'), findsOneWidget);

    // Tap on 'Profile' tab
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    // Verify Profile screen loaded
    expect(find.text('Player Profile'), findsOneWidget);
  });
}
