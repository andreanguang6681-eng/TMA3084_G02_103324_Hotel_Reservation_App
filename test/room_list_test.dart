import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/room_list_page.dart';
import 'package:hotel_reservation_app/room_type.dart';

void main() {
  Future<void> pumpRoomList(
    WidgetTester tester, {
    required RoomPreference preferred,
    required int guests,
    required String checkIn,
  }) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: RoomListPage(
          preferred: preferred,
          guests: guests,
          checkIn: checkIn,
        ),
      ),
    );
  }

  testWidgets('displays all three available room types', (tester) async {
    await pumpRoomList(
      tester,
      preferred: RoomPreference.double,
      guests: 2,
      checkIn: '20/12/2026',
    );

    expect(find.text('Choose Your Room'), findsOneWidget);
    expect(find.text('Single Room'), findsOneWidget);
    expect(find.text('Double Room'), findsOneWidget);
    expect(find.text('Family Room'), findsOneWidget);
  });

  testWidgets('displays the booking summary', (tester) async {
    await pumpRoomList(
      tester,
      preferred: RoomPreference.double,
      guests: 3,
      checkIn: '20/12/2026',
    );

    expect(find.text('Check-in: 20/12/2026'), findsOneWidget);
    expect(find.text('3 guests'), findsOneWidget);
  });

  testWidgets('preferred room is expanded initially', (tester) async {
    await pumpRoomList(
      tester,
      preferred: RoomPreference.family,
      guests: 4,
      checkIn: '20/12/2026',
    );

    expect(find.text('Four guests, two beds, living area.'), findsOneWidget);
  });

  testWidgets('user can expand the single room details', (tester) async {
    await pumpRoomList(
      tester,
      preferred: RoomPreference.double,
      guests: 2,
      checkIn: '20/12/2026',
    );

    await tester.tap(find.text('Single Room'));
    await tester.pumpAndSettle();

    expect(find.text('One guest, one comfortable single bed.'), findsOneWidget);
  });
}
