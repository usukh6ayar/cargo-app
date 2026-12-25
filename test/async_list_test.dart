import 'package:cargo/widgets/async_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget wrap({List<String>? items, String? error, VoidCallback? onRetry}) {
    return MaterialApp(
      home: Scaffold(
        body: AsyncList<String>(
          items: items,
          error: error,
          onRetry: () async => onRetry?.call(),
          itemBuilder: (_, s) => Text(s),
        ),
      ),
    );
  }

  testWidgets('items null бол ачаалж байна', (tester) async {
    await tester.pumpWidget(wrap());
    expect(find.text('Ачаалж байна...'), findsOneWidget);
  });

  testWidgets('алдаа гарвал дахин оролдох товч ажиллана', (tester) async {
    var retried = 0;
    await tester.pumpWidget(wrap(error: 'x', onRetry: () => retried++));
    expect(find.text('Алдаа гарлаа'), findsOneWidget);
    await tester.tap(find.text('Дахин оролдох'));
    expect(retried, 1);
  });

  testWidgets('хоосон жагсаалт', (tester) async {
    await tester.pumpWidget(wrap(items: []));
    expect(find.text('Ачаа алга'), findsOneWidget);
  });

  testWidgets('өгөгдөлтэй үед мөрүүд харагдана', (tester) async {
    await tester.pumpWidget(wrap(items: ['SF1432987650', 'YT8890123456']));
    expect(find.text('SF1432987650'), findsOneWidget);
    expect(find.text('YT8890123456'), findsOneWidget);
  });
}
