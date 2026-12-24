import 'package:cargo/core/shipment_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const s = ShipmentStatus.values;

  test('төлөвийн дараалал ба нэр', () {
    expect(s.map((e) => e.label).toList(), [
      'Бүртгүүлсэн',
      'Агуулахад ирсэн',
      'Тээвэрлэж байна',
      'УБ-д ирсэн',
      'Олгосон',
    ]);
    expect(ShipmentStatus.registered.next, ShipmentStatus.inWarehouse);
    expect(ShipmentStatus.delivered.next, isNull);
    expect(ShipmentStatus.fromIndex(3), ShipmentStatus.arrivedUb);
  });

  group('transitionError', () {
    test('нэг алхам урагш → зөвшөөрнө', () {
      expect(
        transitionError(
          ShipmentStatus.registered,
          ShipmentStatus.inWarehouse,
          null,
        ),
        isNull,
      );
      expect(
        transitionError(
          ShipmentStatus.inWarehouse,
          ShipmentStatus.inTransit,
          2.4,
        ),
        isNull,
      );
    });

    test('алгасах хориотой', () {
      expect(
        transitionError(
          ShipmentStatus.registered,
          ShipmentStatus.inTransit,
          2.4,
        ),
        isNotNull,
      );
    });

    test('буцаах хориотой', () {
      expect(
        transitionError(
          ShipmentStatus.arrivedUb,
          ShipmentStatus.inTransit,
          2.4,
        ),
        isNotNull,
      );
    });

    test('жингүй ачааг «Тээвэрлэж байна» болгохгүй', () {
      expect(
        transitionError(
          ShipmentStatus.inWarehouse,
          ShipmentStatus.inTransit,
          null,
        ),
        'Жингүй ачааг тээвэрлэх боломжгүй',
      );
    });
  });

  test('«Олгосон»-оос цааш шилжихгүй', () {
    expect(advanceError(ShipmentStatus.delivered, 2.4), isNotNull);
    expect(advanceError(ShipmentStatus.arrivedUb, 2.4), isNull);
  });

  test('засах, жинлэх эрх', () {
    expect(canEdit(ShipmentStatus.registered), isTrue);
    expect(canEdit(ShipmentStatus.inWarehouse), isFalse);
    expect(canWeigh(ShipmentStatus.inWarehouse), isTrue);
    expect(canWeigh(ShipmentStatus.registered), isFalse);
    expect(canWeigh(ShipmentStatus.inTransit), isFalse);
  });
}
