enum ShipmentStatus {
  registered('Бүртгүүлсэн'),
  inWarehouse('Агуулахад ирсэн'),
  inTransit('Тээвэрлэж байна'),
  arrivedUb('УБ-д ирсэн'),
  delivered('Олгосон');

  const ShipmentStatus(this.label);
  final String label;

  // DB-d index (0..4) hadgalna
  static ShipmentStatus fromIndex(int i) => ShipmentStatus.values[i];

  ShipmentStatus? get next =>
      this == delivered ? null : ShipmentStatus.values[index + 1];
}

// zasah, ustgah zovhon "Burtguulsen" uyd
bool canEdit(ShipmentStatus s) => s == ShipmentStatus.registered;

// jin zovhon "Aguulahad irsen" uyd
bool canWeigh(ShipmentStatus s) => s == ShipmentStatus.inWarehouse;

// null = zovshoorno, ugui bol aldaanii message
String? transitionError(
  ShipmentStatus from,
  ShipmentStatus to,
  double? weightKg,
) {
  if (from == ShipmentStatus.delivered) {
    return 'Ачаа аль хэдийн олгогдсон';
  }
  if (to.index != from.index + 1) {
    return 'Зөвхөн дараагийн шат руу шилжинэ';
  }
  if (to == ShipmentStatus.inTransit && weightKg == null) {
    return 'Жингүй ачааг тээвэрлэх боломжгүй';
  }
  return null;
}

String? advanceError(ShipmentStatus current, double? weightKg) {
  final next = current.next;
  if (next == null) return 'Ачаа аль хэдийн олгогдсон';
  return transitionError(current, next, weightKg);
}
