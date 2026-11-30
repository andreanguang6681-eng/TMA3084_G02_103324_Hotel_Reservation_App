import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/booking_form_page.dart';
import 'package:hotel_reservation_app/room_list_page.dart';

void main() {
  Future<void> pumpForm(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: BookingFormPage()));
  }

  Finder nameField() => find.byType(TextFormField).at(0);

  Finder phoneField() => find.byType(TextFormField).at(1);

  Finder reserveButton() => find.byType(FilledButton);

  testWidgets('AC1: empty form displays four validation errors', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.tap(reserveButton());
    await tester.pumpAndSettle();

    expect(find.text('Please enter your name'), findsOneWidget);
    expect(find.text('Please enter your phone number'), findsOneWidget);
    expect(find.text('Choose a check-in date'), findsOneWidget);
    expect(find.text('Please accept the hotel policy'), findsOneWidget);
  });

  testWidgets('AC2: invalid phone number is rejected', (tester) async {
    await pumpForm(tester);

    await tester.enterText(phoneField(), '12345');

    await tester.tap(reserveButton());
    await tester.pumpAndSettle();

    expect(find.text('Use 10 or 11 digits, numbers only'), findsOneWidget);
  });

  testWidgets('AC3: name shorter than 3 characters is rejected', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.enterText(nameField(), 'Al');

    await tester.tap(reserveButton());
    await tester.pumpAndSettle();

    expect(find.text('Name must have at least 3 characters'), findsOneWidget);
  });

  testWidgets('AC4: valid booking opens the room list', (tester) async {
    await pumpForm(tester);

    await tester.enterText(nameField(), 'Andrea');
    await tester.enterText(phoneField(), '0123456789');

    await tester.tap(find.text('Choose check-in date'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('I accept the hotel policy'));
    await tester.pumpAndSettle();

    await tester.tap(reserveButton());
    await tester.pumpAndSettle();

    expect(find.byType(RoomListPage), findsOneWidget);
    expect(find.text('Choose Your Room'), findsOneWidget);
  });

  testWidgets('AC5: typing a valid name removes the name error', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.tap(reserveButton());
    await tester.pumpAndSettle();

    expect(find.text('Please enter your name'), findsOneWidget);

    await tester.enterText(nameField(), 'Andrea');
    await tester.pumpAndSettle();

    expect(find.text('Please enter your name'), findsNothing);
  });
}
