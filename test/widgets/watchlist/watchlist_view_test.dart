import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:mpx/views/watchlist_view.dart';
import 'package:mpx/viewmodels/watchlist_view_model.dart';

void main() {
  testWidgets('watchlist with no movies displays message and button',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => WatchlistViewModel(),
        child: const MaterialApp(
          home: WatchlistView(),
        ),
      ),
    );

    expect(find.text('My Watchlist'), findsOneWidget);
    expect(find.text('Nothing on your watchlist yet'), findsOneWidget);
    expect(find.text('Discover Movies'), findsOneWidget);
  });

  testWidgets('discover movies button on watchlist page returns to discovery page',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => WatchlistViewModel(),
        child: MaterialApp(
          home: Builder(
            builder: (context) {
              return Scaffold(
                body: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const WatchlistView(),
                      ),
                    );
                  },
                  child: const Text('Open Watchlist'),
                ),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Watchlist'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Discover Movies'));
    await tester.pumpAndSettle();

    expect(find.text('Open Watchlist'), findsOneWidget);
    expect(find.text('My Watchlist'), findsNothing);
  });
}
