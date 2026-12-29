import 'package:flutter/material.dart';
import '../../core/constants/safety_constants.dart';
import '../../models/building.dart';
import '../../state/app_controller.dart';

class BuildingFormScreen extends StatefulWidget {
  final AppController controller;
  final Building? existing;

  const BuildingFormScreen({
    super.key,
    required this.controller,
    this.existing,
  });

  @override
  State<BuildingFormScreen> createState() => _BuildingFormScreenState();
}

class _BuildingFormScreenState extends State<BuildingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _addressCtrl;
  late String _type;
  int _floorCount = 2;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.existing?.name ?? '');
    _addressCtrl = TextEditingController(text: widget.existing?.address ?? '');
    _type = widget.existing?.type ?? SafetyConstants.buildingTypes.first;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (widget.existing == null) {
      await widget.controller.addBuilding(
        name: _nameCtrl.text,
        address: _addressCtrl.text,
        type: _type,
        initialFloors: _floorCount,
      );
    } else {
      await widget.controller.updateBuilding(
        id: widget.existing!.id,
        name: _nameCtrl.text,
        address: _addressCtrl.text,
        type: _type,
      );
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.controller.strings;
    final editing = widget.existing != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? s.t('edit_building') : s.t('add_building')),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: InputDecoration(
                labelText: s.t('building_name'),
                prefixIcon: const Icon(Icons.apartment_rounded),
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter building name' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _addressCtrl,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: s.t('address'),
                prefixIcon: const Icon(Icons.location_on_outlined),
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter address' : null,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: SafetyConstants.buildingTypes.contains(_type)
                  ? _type
                  : SafetyConstants.buildingTypes.first,
              decoration: InputDecoration(
                labelText: s.t('building_type'),
                prefixIcon: const Icon(Icons.category_outlined),
              ),
              items: SafetyConstants.buildingTypes
                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                  .toList(),
              onChanged: (v) => setState(() => _type = v ?? 'Office'),
            ),
            if (!editing) ...[
              const SizedBox(height: 18),
              Row(
                children: [
                  const Icon(Icons.layers_rounded),
                  const SizedBox(width: 8),
                  Text(
                    'Initial Floors: $_floorCount',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              Slider(
                min: 1,
                max: 10,
                divisions: 9,
                value: _floorCount.toDouble(),
                label: '$_floorCount',
                onChanged: (v) => setState(() => _floorCount = v.round()),
              ),
            ],
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_rounded),
              label: Text(s.t('save')),
            ),
          ],
        ),
      ),
    );
  }
}
