import 'package:flutter/material.dart';
import '../../core/constants/safety_constants.dart';
import '../../core/utils/id_generator.dart';
import '../../models/safety_marker.dart';
import '../../state/app_controller.dart';

class ExitManagerScreen extends StatefulWidget {
  final AppController controller;
  final String buildingId;
  final String floorId;

  const ExitManagerScreen({
    super.key,
    required this.controller,
    required this.buildingId,
    required this.floorId,
  });

  @override
  State<ExitManagerScreen> createState() => _ExitManagerScreenState();
}

class _ExitManagerScreenState extends State<ExitManagerScreen> {
  SafetyMarkerType? _filter;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final b = widget.controller.buildings.where((x) => x.id == widget.buildingId).firstOrNull;
        final f = b?.floors.where((x) => x.id == widget.floorId).firstOrNull;
        if (b == null || f == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Exits & Equipment')),
            body: const Center(child: Text('Floor not found.')),
          );
        }

        final items = _filter == null
            ? f.markers
            : f.markers.where((m) => m.type == _filter).toList();

        return Scaffold(
          appBar: AppBar(title: Text('${f.label} — Exits & Gear')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _addDialog(context),
            icon: const Icon(Icons.add_location_alt_rounded),
            label: const Text('Add Marker'),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _CountBadge(label: 'Exits', value: f.exits.length, color: AppColors.safeGreen),
                        _CountBadge(label: 'Available', value: f.availableExits.length, color: AppColors.primaryBlue),
                        _CountBadge(label: 'Blocked', value: f.exits.length - f.availableExits.length, color: AppColors.emergencyRed),
                        _CountBadge(label: 'Total Gear', value: f.markers.length, color: AppColors.warningAmber),
                      ],
                    ),
                  ),
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        selected: _filter == null,
                        label: const Text('All'),
                        onSelected: (_) => setState(() => _filter = null),
                      ),
                    ),
                    ...SafetyMarkerType.values.map(
                      (t) => Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          selected: _filter == t,
                          label: Text(t.label),
                          onSelected: (_) => setState(() => _filter = t),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? const Center(child: Text('No markers in this category.'))
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                        itemCount: items.length,
                        itemBuilder: (context, idx) {
                          final m = items[idx];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: m.blocked ? Colors.grey : m.type.color,
                                child: Icon(m.blocked ? Icons.block : m.type.icon, color: Colors.white, size: 18),
                              ),
                              title: Text(m.label, style: const TextStyle(fontWeight: FontWeight.w700)),
                              subtitle: Text(
                                '${m.type.label} • (${m.x.round()}, ${m.y.round()})${m.accessible ? " • Accessible" : ""}${m.blocked ? " • BLOCKED" : ""}',
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: m.blocked ? 'Mark Active' : 'Mark Blocked',
                                    icon: Icon(
                                      m.blocked ? Icons.check_circle_outline : Icons.block_rounded,
                                      color: m.blocked ? AppColors.safeGreen : AppColors.warningAmber,
                                    ),
                                    onPressed: () {
                                      widget.controller.addOrUpdateMarker(
                                        widget.buildingId,
                                        widget.floorId,
                                        m.copyWith(blocked: !m.blocked),
                                      );
                                    },
                                  ),
                                  IconButton(
                                    tooltip: 'Delete',
                                    icon: const Icon(Icons.delete_outline, color: AppColors.emergencyRed),
                                    onPressed: () => widget.controller.deleteMarker(
                                      widget.buildingId,
                                      widget.floorId,
                                      m.id,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _addDialog(BuildContext context) async {
    final labelCtrl = TextEditingController();
    SafetyMarkerType type = _filter ?? SafetyMarkerType.exit;
    bool accessible = true;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => AlertDialog(
          title: const Text('Add Safety Marker'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<SafetyMarkerType>(
                initialValue: type,
                decoration: const InputDecoration(labelText: 'Category'),
                items: SafetyMarkerType.values
                    .map((t) => DropdownMenuItem(value: t, child: Text(t.label)))
                    .toList(),
                onChanged: (v) => setModal(() => type = v ?? type),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: labelCtrl,
                decoration: const InputDecoration(labelText: 'Marker Name'),
              ),
              SwitchListTile(
                title: const Text('Accessible'),
                value: accessible,
                onChanged: (v) => setModal(() => accessible = v),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                widget.controller.addOrUpdateMarker(
                  widget.buildingId,
                  widget.floorId,
                  SafetyMarker(
                    id: IdGenerator.next('mk'),
                    type: type,
                    label: labelCtrl.text.trim().isEmpty ? type.label : labelCtrl.text.trim(),
                    x: 480,
                    y: 330,
                    accessible: accessible,
                  ),
                );
                Navigator.pop(ctx);
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
    labelCtrl.dispose();
  }
}

class _CountBadge extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _CountBadge({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$value',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color),
        ),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}
