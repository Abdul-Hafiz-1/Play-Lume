import 'package:flutter_test/flutter_test.dart';
import 'package:play_lumee/main.dart';

void main() {
  testWidgets('Play Lume initial smoke test', (WidgetTester tester) async {
    // Build PlayLumeApp and trigger initial frames.
    await tester.pumpWidget(const PlayLumeApp());
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    // Verify that the welcoming entry screen mounts cleanly.
    expect(find.text('Pick your nickname'), findsOneWidget);
    expect(find.text('Enter the table'), findsOneWidget);
  });
}
