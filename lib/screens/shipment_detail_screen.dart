import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/app_exception.dart';
import '../core/format.dart';
import '../core/pricing.dart';
import '../core/shipment_status.dart';
import '../data/shipment_repository.dart';
import '../models/shipment.dart';
import '../models/status_event.dart';
import '../providers/admin_shipments_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/user_shipments_provider.dart';
import '../theme.dart';
import '../widgets/async_list.dart';
import '../widgets/page_scaffold.dart';
import '../widgets/status_chip.dart';
import '../widgets/status_timeline.dart';
import '../widgets/weigh_dialog.dart';

class ShipmentDetailScreen extends StatefulWidget {
  const ShipmentDetailScreen({super.key, required this.shipmentId});
  final int shipmentId;

  @override
  State<ShipmentDetailScreen> createState() => _ShipmentDetailScreenState();
}

class _ShipmentDetailScreenState extends State<ShipmentDetailScreen> {
  Shipment? _shipment;
  List<StatusEvent> _history = const [];
  bool _loaded = false;
  String? _error;
  // build dotor context.read duudahgui gej initState-d neg udaa avna
  late final bool _isAdmin;

  @override
  void initState() {
    super.initState();
    _isAdmin = context.read<AuthProvider>().user?.isAdmin ?? false;
    _load();
  }

  // initState-ees duudagdah tul await-aas omno setState hiihgui
  Future<void> _load() async {
    final repo = context.read<ShipmentRepository>();
    // admin buh achaag harna, user zovhon ooriihiig
    final ownerId = _isAdmin ? null : context.read<AuthProvider>().user?.id;
    try {
      final s = await repo.findById(widget.shipmentId, ownerId: ownerId);
      final h = s == null ? <StatusEvent>[] : await repo.history(s.id!);
      if (!mounted) return;
      setState(() {
        _shipment = s;
        _history = h;
        _error = null;
        _loaded = true;
      });
    } catch (_) {
      if (mounted) setState(() => _error = 'Алдаа гарлаа');
    }
  }

  Future<void> _edit() async {
    await context.push('/user/shipment/${widget.shipmentId}/edit');
    if (mounted) _load();
  }

  Future<void> _delete() async {
    if (!await confirmDelete(context) || !mounted) return;
    await _run(() async {
      await context.read<UserShipmentsProvider>().remove(widget.shipmentId);
      if (mounted) context.pop();
    });
  }

  Future<void> _weigh() async {
    final w = await showWeighDialog(context, initial: _shipment?.weightKg);
    if (w == null || !mounted) return;
    final admin = context.read<AdminShipmentsProvider>();
    await _run(() => admin.weigh(widget.shipmentId, w));
    if (mounted) _load();
  }

  Future<void> _advance() async {
    final admin = context.read<AdminShipmentsProvider>();
    await _run(() => admin.advance(widget.shipmentId));
    if (mounted) _load();
  }

  // duremd zorison bol AppException -> SnackBar
  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } on AppException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Widget _body(Shipment? s) {
    if (_error != null) {
      return StateView(
        icon: Icons.wifi_off,
        title: 'Алдаа гарлаа',
        action: OutlinedButton(
          style: OutlinedButton.styleFrom(minimumSize: const Size(160, 44)),
          onPressed: _load,
          child: const Text('Дахин оролдох'),
        ),
      );
    }
    if (!_loaded) {
      return const StateView(icon: null, title: 'Ачаалж байна...');
    }
    if (s == null) {
      return const StateView(icon: Icons.search_off, title: 'Ачаа олдсонгүй');
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      children: [
        _InfoCard(s),
        if (_isAdmin) ...[
          const SizedBox(height: 12),
          GlassCard(
            child: Text.rich(
              TextSpan(
                text: 'Эзэн: ',
                style: const TextStyle(color: AppColors.muted),
                children: [
                  TextSpan(
                    text: '${s.ownerName}, ${s.ownerPhone}',
                    style: const TextStyle(
                      color: AppColors.dark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 20),
        const Text(
          'Төлөвийн түүх',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        StatusTimeline(history: _history, current: s.status),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = _shipment;
    return PageScaffold(
      title: 'Дэлгэрэнгүй',
      body: _body(s),
      bottom: s == null
          ? null
          : _isAdmin
          ? _adminActions(s)
          : _userActions(s),
    );
  }

  // zovhon "Burtguulsen" uyd zasah, ustgah tovch garna
  Widget? _userActions(Shipment s) {
    if (!canEdit(s.status)) return null;
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger),
            onPressed: _delete,
            child: const Text('Устгах'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton(onPressed: _edit, child: const Text('Засах')),
        ),
      ],
    );
  }

  Widget? _adminActions(Shipment s) {
    final next = s.status.next;
    if (next == null) return null; // Олгосон -> tsaash shat baihgui
    final blocked = advanceError(s.status, s.weightKg);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (canWeigh(s.status)) ...[
          OutlinedButton(
            key: const Key('weigh_button'),
            onPressed: _weigh,
            child: const Text('Жин оруулах'),
          ),
          const SizedBox(height: 10),
        ],
        // hored bol ulaan, darah bolomjgui, shaltgaan n tovch deeree
        FilledButton(
          key: const Key('advance_button'),
          style: FilledButton.styleFrom(
            disabledBackgroundColor: AppColors.danger,
            disabledForegroundColor: Colors.white,
          ),
          onPressed: blocked == null ? _advance : null,
          child: Text(blocked ?? 'Дараагийн төлөв: ${next.label}'),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard(this.s);
  final Shipment s;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.trackCode,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  s.description,
                  style: const TextStyle(color: AppColors.muted),
                ),
              ),
              StatusChip(s.status),
            ],
          ),
          const Divider(height: 28),
          Row(
            children: [
              _Stat('Жин', s.weightKg == null ? '—' : formatKg(s.weightKg!)),
              _Stat('Үнэ', s.price == null ? '—' : formatMnt(s.price!)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
