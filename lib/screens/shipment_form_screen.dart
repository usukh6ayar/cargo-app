import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/app_exception.dart';
import '../core/validators.dart';
import '../data/shipment_repository.dart';
import '../models/shipment.dart';
import '../providers/user_shipments_provider.dart';
import '../widgets/async_list.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/page_scaffold.dart';

// shipmentId null = nemeh, ugui bol zasah
class ShipmentFormScreen extends StatefulWidget {
  const ShipmentFormScreen({super.key, this.shipmentId});
  final int? shipmentId;

  @override
  State<ShipmentFormScreen> createState() => _ShipmentFormScreenState();
}

class _ShipmentFormScreenState extends State<ShipmentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _track;
  late final TextEditingController _desc;
  Shipment? _initial;
  String? _trackError; // DB-ees irsen davhardliin aldaa
  bool _busy = false;

  bool get _isEdit => widget.shipmentId != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      _initial = context.read<UserShipmentsProvider>().byId(widget.shipmentId!);
    }
    _track = TextEditingController(text: _initial?.trackCode);
    _desc = TextEditingController(text: _initial?.description);
  }

  @override
  void dispose() {
    _track.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    final p = context.read<UserShipmentsProvider>();
    try {
      if (_isEdit) {
        await p.edit(_initial!.id!, _track.text, _desc.text);
      } else {
        await p.add(_track.text, _desc.text);
      }
      if (mounted) context.pop();
    } on AppException catch (e) {
      if (!mounted) return;
      if (e.message == ShipmentRepository.duplicateTrack) {
        setState(() => _trackError = e.message);
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = _isEdit ? 'Ачаа засах' : 'Ачаа нэмэх';
    if (_isEdit && _initial == null) {
      return PageScaffold(
        title: title,
        body: const StateView(icon: Icons.search_off, title: 'Ачаа олдсонгүй'),
      );
    }
    return PageScaffold(
      title: title,
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          children: [
            const FieldLabel('Трак код'),
            TextFormField(
              key: const Key('track_field'),
              controller: _track,
              maxLength: 20,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                hintText: 'SF1432987650',
                helperText: '8–20 тэмдэгт, зөвхөн латин үсэг, тоо',
                counterText: '',
              ),
              forceErrorText: _trackError,
              // kodoo oorchilmogts davhardliin aldaa arilna
              onChanged: (_) {
                if (_trackError != null) setState(() => _trackError = null);
              },
              validator: validateTrackCode,
            ),
            const SizedBox(height: 12),
            const FieldLabel('Барааны тайлбар'),
            TextFormField(
              key: const Key('desc_field'),
              controller: _desc,
              minLines: 4,
              maxLines: 6,
              decoration: const InputDecoration(
                helperText: 'Хоосон байж болохгүй',
              ),
              validator: validateDescription,
            ),
          ],
        ),
      ),
      bottom: FilledButton(
        key: const Key('save_shipment'),
        onPressed: _busy ? null : _save,
        child: const Text('Хадгалах'),
      ),
    );
  }
}
