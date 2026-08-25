import 'package:animations_mockup/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('gallery app starts with the main destinations', (tester) async {
    await tester.pumpWidget(const MockupGalleryApp());

    expect(find.text('Hospital'), findsOneWidget);
    expect(find.text('Climate'), findsOneWidget);
    expect(find.text('Finance'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('hospital search stays dismissed after tapping outside', (
    tester,
  ) async {
    await tester.pumpWidget(const MockupGalleryApp());

    await tester.tap(find.byKey(const ValueKey('hospital-search-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isTrue);

    await tester.tapAt(const Offset(24, 180));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));

    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
  });
}
