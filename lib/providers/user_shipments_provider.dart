import 'package:flutter/foundation.dart';

import '../data/shipment_repository.dart';
import '../core/shipment_status.dart';
import '../models/shipment.dart';

class UserShipmentsProvider extends ChangeNotifier {
  UserShipmentsProvider(this._repo, this.ownerId);
  final ShipmentRepository _repo;
  final int ownerId;

  List<Shipment>? _items;
  bool _loading = false;
  String? _error;
  bool _disposed = false;

  List<Shipment>? get items => _items;
  bool get loading => _loading;
  String? get error => _error;

  Iterable<Shipment> get _unpaid =>
      (_items ?? const []).where((s) => !s.isPaid && s.price != null);

  Iterable<Shipment> get _undelivered =>
      (_items ?? const []).where((s) => s.status != ShipmentStatus.delivered);

  int get undeliveredTotal =>
      _undelivered.fold(0, (sum, s) => sum + (s.price ?? 0));
  int get undeliveredCount => _undelivered.length;
  int get unpricedUndeliveredCount =>
      _undelivered.where((s) => s.price == null).length;

  // olgogdoogui achaanuudiin une (jingui bol 0 gej tootsno)
  int get unpaidTotal => _unpaid.fold(0, (sum, s) => sum + (s.price ?? 0));
  int get unpaidCount => _unpaid.length;
  int get unpricedCount =>
      (_items ?? const <Shipment>[]).where((s) => s.price == null).length;
  int get paidTotal => (_items ?? const <Shipment>[])
      .where((s) => s.isPaid)
      .fold(0, (sum, s) => sum + (s.price ?? 0));

  // ehleed SQLite-iig haruulna, daraa n oor tohooromjiin oorchloltiig tatna
  Future<void> refresh() async {
    await load();
    if (await _repo.sync(ownerId: ownerId) && !_disposed) await load();
  }

  Future<void> load() async {
    _loading = true;
    _error = null;
    _notify();
    try {
      _items = await _repo.listMine(ownerId);
    } catch (e) {
      _error = 'Алдаа гарлаа';
    } finally {
      _loading = false;
      _notify();
    }
  }

  Shipment? byId(int id) {
    for (final s in _items ?? const <Shipment>[]) {
      if (s.id == id) return s;
    }
    return null;
  }

  // AppException-iig form ooroo barij talbar door haruulna
  Future<void> add(String trackCode, String description) async {
    await _repo.add(
      ownerId: ownerId,
      trackCode: trackCode,
      description: description,
    );
    await load();
  }

  Future<void> edit(int id, String trackCode, String description) async {
    await _repo.update(
      id: id,
      ownerId: ownerId,
      trackCode: trackCode,
      description: description,
    );
    await load();
  }

  Future<void> remove(int id) async {
    await _repo.delete(id: id, ownerId: ownerId);
    await load();
  }

  // logout hiivel load duusahaas omno dispose bolj magadgui
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
