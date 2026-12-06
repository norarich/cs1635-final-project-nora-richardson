import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:mpx/views/watchlist_view.dart';
import 'package:mpx/viewmodels/watchlist_view_model.dart';

void main() {
  testWidgets('watchlist with no movies supports text scaling',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          textScaler: TextScaler.linear(2.0),
        ),
        child: ChangeNotifierProvider(
          create: (_) => WatchlistViewModel(),
          child: const MaterialApp(
            home: WatchlistView(),
          ),
        ),
      ),
    );

    expect(find.text('Nothing on your watchlist yet'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}