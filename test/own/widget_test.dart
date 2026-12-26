import 'package:cargo_app/core/theme.dart';
import 'package:cargo_app/models/shipment.dart';
import 'package:cargo_app/models/shipment_status.dart';
import 'package:cargo_app/widgets/async_list.dart';
import 'package:cargo_app/widgets/shipment_tile.dart';
import 'package:cargo_app/widgets/status_timeline.dart';
import 'package:cargo_app/widgets/weight_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget wrap(Widget child) => MaterialApp(
  theme: buildTheme(),
  home: Scaffold(body: child),
);

void main() {
  testWidgets('ачааны мөр: код, төлөв, үнэ; эзэн зөвхөн админд', (tester) async {
    final shipment = Shipment(
      id: 1,
      ownerId: 1,
      ownerName: 'Бат',
      ownerPhone: '99112233',
      trackCode: 'ABCD1234',
      description: 'Гутал',
      status: ShipmentStatus.arrivedWarehouse,
      createdAt: DateTime(2026),
      weightGrams: 2000,
      price: 5200,
    );
    await tester.pumpWidget(wrap(ShipmentTile(shipment: shipment, onTap: () {})));
    expect(find.text('ABCD1234'), findsOneWidget);
    expect(find.text('Агуулахад ирсэн'), findsOneWidget);
    expect(find.text('5,200₮'), findsOneWidget);
    expect(find.textContaining('99112233'), findsNothing);

    await tester.pumpWidget(wrap(ShipmentTile(shipment: shipment, onTap: () {}, showOwner: true)));
    expect(find.text('Бат · 99112233'), findsOneWidget);
  });

  testWidgets('жин бичихэд үнэ шууд бодогдоно, буруу жинг хадгалахгүй', (tester) async {
    await tester.pumpWidget(wrap(const WeightDialog()));
    await tester.enterText(find.byType(TextFormField), '2');
    await tester.pump();
    expect(find.text('Үнэ: 5,200₮'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '0');
    await tester.tap(find.text('Хадгалах'));
    await tester.pump();
    expect(find.byType(WeightDialog), findsOneWidget);
  });

  testWidgets('жагсаалтын 4 төлөв', (tester) async {
    var retried = false;
    Widget list({List<String> items = const [], bool loading = false, String? error}) => wrap(
      AsyncList<String>(
        items: items,
        isLoading: loading,
        error: error,
        emptyMessage: 'Хоосон',
        onRefresh: () async => retried = true,
        itemBuilder: Text.new,
      ),
    );
    await tester.pumpWidget(list(loading: true));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpWidget(list());
    expect(find.text('Хоосон'), findsOneWidget);
    await tester.pumpWidget(list(items: ['A', 'B']));
    expect(find.text('B'), findsOneWidget);
    await tester.pumpWidget(list(error: 'Алдаа'));
    await tester.tap(find.text('Дахин оролдох'));
    expect(retried, isTrue);
  });

  testWidgets('явц дээрээс доош 5 алхам, хүрсэн алхам огноотой', (tester) async {
    await tester.pumpWidget(
      wrap(
        StatusTimeline(
          current: ShipmentStatus.arrivedWarehouse,
          history: [
            StatusEntry(status: ShipmentStatus.registered, changedAt: DateTime(2026, 12, 24, 9)),
            StatusEntry(
              status: ShipmentStatus.arrivedWarehouse,
              changedAt: DateTime(2026, 12, 25, 10),
            ),
          ],
        ),
      ),
    );
    final tops = [for (final s in ShipmentStatus.values) tester.getTopLeft(find.text(s.label)).dy];
    expect(tops, [...tops]..sort());
    expect(tops.toSet(), hasLength(5));
    expect(find.byIcon(Icons.check), findsNWidgets(2));
    expect(find.text('2026-12-25 10:00'), findsOneWidget);
  });
}
