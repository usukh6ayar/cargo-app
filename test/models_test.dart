import 'package:cargo/core/shipment_status.dart';
import 'package:cargo/models/app_user.dart';
import 'package:cargo/models/shipment.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Shipment toMap → fromMap', () {
    final s = Shipment(
      ownerId: 2,
      trackCode: 'ZT7312048865',
      description: 'Ширээний чийдэн',
      weightKg: 2.4,
      price: 6480,
      status: ShipmentStatus.inWarehouse,
      createdAt: DateTime(2026, 12, 14, 10, 20),
    );
    final back = Shipment.fromMap({...s.toMap(), 'id': 1});

    expect(back.id, 1);
    expect(back.trackCode, 'ZT7312048865');
    expect(back.weightKg, 2.4);
    expect(back.price, 6480);
    expect(back.status, ShipmentStatus.inWarehouse);
    expect(back.createdAt, DateTime(2026, 12, 14, 10, 20));
  });

  test('AppUser role', () {
    final u = AppUser.fromMap({
      'id': 1,
      'name': 'Админ',
      'phone': '99000000',
      'role': 'admin',
    });
    expect(u.isAdmin, isTrue);
  });
}
