import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/safety_constants.dart';
import '../../core/utils/id_generator.dart';
import '../../models/evacuation_route.dart';
import '../../models/floor_plan.dart';
import '../../models/safety_marker.dart';
import '../../state/app_controller.dart';
import '../../widgets/floor_map_canvas.dart';
import '../../widgets/safety_banner.dart';
import 'exit_manager_screen.dart';
import 'plan_summary_screen.dart';

enum _ToolMode { inspect, addMarker, addZone }

class MapPlannerScreen extends StatefulWidget {
  final AppController controller;

  const MapPlannerScreen({super.key, required this.controller});

  @override
  State<MapPlannerScreen> createState() => _MapPlannerScreenState();
}

class _MapPlannerScreenState extends State<MapPlannerScreen> {
  _ToolMode _tool = _ToolMode.inspect;
  SafetyMarkerType _selectedMarkerType = SafetyMarkerType.exit;
  ZoneType _selectedZoneType = ZoneType.blocked;
  String? _selectedStartRoomId;
  final ImagePicker _picker = ImagePicker();

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final s = c.strings;
    final building = c.activeBuilding;
    final floor = c.activeFloor;

    if (building == null || floor == null) {
      return Scaffold(
        appBar: AppBar(title: Text(s.t('map_title'))),
        body: const Center(
          child: Text('Add a building and floor first to plan evacuation routes.'),
        ),
      );
    }

    final rooms = floor.rooms;
    final activeStartRoom = rooms.where((r) => r.id == _selectedStartRoomId).firstOrNull ??
        (rooms.isNotEmpty ? rooms.first : null);
    final latestPlan = c.plans.where((p) => p.floorId == floor.id).firstOrNull;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('map_title')),
        actions: [
          IconButton(
            tooltip: s.t('upload_plan'),
            icon: const Icon(Icons.upload_file_rounded),
            onPressed: () => _pickFloorImage(building.id, floor.id),
          ),
          IconButton(
            tooltip: s.t('manage_exits'),
            icon: const Icon(Icons.edit_location_alt_rounded),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ExitManagerScreen(
                    controller: c,
                    buildingId: building.id,
                    floorId: floor.id,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          // Building & Floor selector
          Row(
            children: [
              Expanded(
                flex: 3,
                child: DropdownButtonFormField<String>(
                  initialValue: building.id,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Building',
                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  ),
                  items: c.buildings
                      .map((b) => DropdownMenuItem(
                            value: b.id,
                            child: Text(b.name, overflow: TextOverflow.ellipsis),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setState(() => _selectedStartRoomId = null);
                      c.selectBuilding(v);
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<String>(
                  initialValue: floor.id,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Floor',
                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  ),
                  items: building.floors
                      .map((f) => DropdownMenuItem(
                            value: f.id,
                            child: Text(f.label, overflow: TextOverflow.ellipsis),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setState(() => _selectedStartRoomId = null);
                      c.selectFloor(v);
                    }
                  },
                ),
              ),
            ],
          ),
          if (building.isTemplate) ...[
            const SizedBox(height: 8),
            Text(
              s.t('template_disclaimer'),
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.warningAmber,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 10),

          // Hazard selector & accessible switch
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ...HazardType.values.map(
                  (h) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      selected: c.selectedHazard == h,
                      label: Text(_hazardLabel(s, h)),
                      avatar: Icon(
                        h == HazardType.fire
                            ? Icons.local_fire_department_rounded
                            : h == HazardType.earthquake
                                ? Icons.terrain_rounded
                                : Icons.air_rounded,
                        size: 16,
                      ),
                      onSelected: (_) => c.setHazard(h),
                    ),
                  ),
                ),
                FilterChip(
                  selected: c.accessibleOnly,
                  label: Text(s.t('accessible_only')),
                  avatar: const Icon(Icons.accessible_rounded, size: 16),
                  onSelected: c.setAccessibleOnly,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Editor mode toolbar
          SegmentedButton<_ToolMode>(
            segments: const [
              ButtonSegment(value: _ToolMode.inspect, icon: Icon(Icons.touch_app_rounded), label: Text('Inspect')),
              ButtonSegment(value: _ToolMode.addMarker, icon: Icon(Icons.add_location_alt_rounded), label: Text('Marker')),
              ButtonSegment(value: _ToolMode.addZone, icon: Icon(Icons.grid_view_rounded), label: Text('Zone')),
            ],
            selected: {_tool},
            onSelectionChanged: (set) => setState(() => _tool = set.first),
          ),
          if (_tool == _ToolMode.addMarker) ...[
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: SafetyMarkerType.values
                    .map((t) => Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            selected: _selectedMarkerType == t,
                            label: Text(t.label, style: const TextStyle(fontSize: 11.5)),
                            onSelected: (_) => setState(() => _selectedMarkerType = t),
                          ),
                        ))
                    .toList(),
              ),
            ),
            const Text(
              'Tap anywhere on the floor map to place the selected safety marker.',
              style: TextStyle(fontSize: 11.5, color: AppColors.mutedText),
            ),
          ],
          if (_tool == _ToolMode.addZone) ...[
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ZoneType.values
                    .map((t) => Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            selected: _selectedZoneType == t,
                            label: Text(t.label, style: const TextStyle(fontSize: 11.5)),
                            onSelected: (_) => setState(() => _selectedZoneType = t),
                          ),
                        ))
                    .toList(),
              ),
            ),
            const Text(
              'Tap on the map to add a Room, Corridor, Accessible Path, Blocked, Locked, or Unsafe zone.',
              style: TextStyle(fontSize: 11.5, color: AppColors.mutedText),
            ),
          ],
          const SizedBox(height: 10),

          // Interactive canvas
          FloorMapCanvas(
            floor: floor,
            onTapMarker: (marker) => _editMarkerDialog(building.id, floor.id, marker),
            onTapZone: _tool == _ToolMode.inspect
                ? (zone) => _editZoneDialog(building.id, floor.id, zone)
                : null,
            onTapCanvas: _tool == _ToolMode.inspect
                ? null
                : (x, y) {
                    if (_tool == _ToolMode.addMarker) {
                      _addMarkerAt(building.id, floor.id, x, y);
                    } else {
                      _addZoneAt(building.id, floor.id, x, y);
                    }
                  },
          ),
          const SizedBox(height: 12),

          // Start room picker + Suggest route button
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: activeStartRoom?.id,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Start Room',
                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  ),
                  items: rooms
                      .map((r) => DropdownMenuItem(
                            value: r.id,
                            child: Text(r.label, overflow: TextOverflow.ellipsis),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedStartRoomId = v),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: () async {
                  final routes = await c.generateRoutesForActiveFloor(
                    startRoom: activeStartRoom,
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          routes.isEmpty
                              ? 'No safe route found! Ensure at least one unblocked exit is reachable.'
                              : 'Generated ${routes.length} safe route(s) avoiding restricted zones.',
                        ),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.alt_route_rounded),
                label: Text(s.t('auto_route')),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Active route chips & summary link
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.route_rounded, color: AppColors.primaryBlue, size: 18),
                      const SizedBox(width: 6),
                      Text(
                        'Planned Routes (${floor.routes.length})',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const Spacer(),
                      if (latestPlan != null)
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => PlanSummaryScreen(
                                  controller: c,
                                  plan: latestPlan,
                                ),
                              ),
                            );
                          },
                          child: Text(s.t('plan_summary')),
                        ),
                    ],
                  ),
                  if (floor.routes.isEmpty)
                    const Text('No routes yet. Tap "Suggest Safe Route".')
                  else
                    ...floor.routes.map(
                      (r) => Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: r.isPrimary ? AppColors.primaryBlue : AppColors.warningAmber,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${r.name}${r.isAccessible ? " • Accessible" : ""} (${r.distanceUnits.round()} units)',
                                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          SafetyBanner(message: s.t('safety_warning'), compact: true),
        ],
      ),
    );
  }

  String _hazardLabel(dynamic s, HazardType h) {
    switch (h) {
      case HazardType.fire:
        return s.t('hazard_fire');
      case HazardType.earthquake:
        return s.t('hazard_earthquake');
      case HazardType.gasLeak:
        return s.t('hazard_gas');
    }
  }

  Future<void> _pickFloorImage(String buildingId, String floorId) async {
    try {
      final file = await _picker.pickImage(source: ImageSource.gallery);
      if (file != null) {
        await widget.controller.setFloorImage(buildingId, floorId, file.path);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not load floor plan image: $e')),
        );
      }
    }
  }

  Future<void> _addMarkerAt(String buildingId, String floorId, double x, double y) async {
    final marker = SafetyMarker(
      id: IdGenerator.next('mk'),
      type: _selectedMarkerType,
      label: '${_selectedMarkerType.shortLabel}-${DateTime.now().second}',
      x: x,
      y: y,
      accessible: _selectedMarkerType == SafetyMarkerType.exit,
    );
    await widget.controller.addOrUpdateMarker(buildingId, floorId, marker);
  }

  Future<void> _addZoneAt(String buildingId, String floorId, double x, double y) async {
    final zone = FloorZone(
      id: IdGenerator.next('zn'),
      label: _selectedZoneType.label,
      type: _selectedZoneType,
      x: (x - 65).clamp(0.0, SafetyConstants.defaultFloorWidth - 130),
      y: (y - 45).clamp(0.0, SafetyConstants.defaultFloorHeight - 90),
      width: 130,
      height: 90,
    );
    await widget.controller.addOrUpdateZone(buildingId, floorId, zone);
  }

  Future<void> _editMarkerDialog(String buildingId, String floorId, SafetyMarker marker) async {
    final ctrl = TextEditingController(text: marker.label);
    bool accessible = marker.accessible;
    bool blocked = marker.blocked;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => AlertDialog(
          title: Text('Edit ${marker.type.label}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: ctrl, decoration: const InputDecoration(labelText: 'Label')),
              SwitchListTile(
                title: const Text('Accessible'),
                value: accessible,
                onChanged: (v) => setModal(() => accessible = v),
              ),
              SwitchListTile(
                title: const Text('Marked Blocked / Unsafe'),
                value: blocked,
                onChanged: (v) => setModal(() => blocked = v),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                widget.controller.deleteMarker(buildingId, floorId, marker.id);
                Navigator.pop(ctx);
              },
              child: const Text('Delete', style: TextStyle(color: AppColors.emergencyRed)),
            ),
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                widget.controller.addOrUpdateMarker(
                  buildingId,
                  floorId,
                  marker.copyWith(label: ctrl.text.trim(), accessible: accessible, blocked: blocked),
                );
                Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    ctrl.dispose();
  }

  Future<void> _editZoneDialog(String buildingId, String floorId, FloorZone zone) async {
    final ctrl = TextEditingController(text: zone.label);
    ZoneType type = zone.type;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => AlertDialog(
          title: const Text('Edit Floor Zone'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: ctrl, decoration: const InputDecoration(labelText: 'Zone Name')),
              const SizedBox(height: 12),
              DropdownButtonFormField<ZoneType>(
                initialValue: type,
                decoration: const InputDecoration(labelText: 'Zone Type'),
                items: ZoneType.values
                    .map((t) => DropdownMenuItem(value: t, child: Text(t.label)))
                    .toList(),
                onChanged: (v) => setModal(() => type = v ?? type),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                widget.controller.deleteZone(buildingId, floorId, zone.id);
                Navigator.pop(ctx);
              },
              child: const Text('Delete', style: TextStyle(color: AppColors.emergencyRed)),
            ),
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                widget.controller.addOrUpdateZone(
                  buildingId,
                  floorId,
                  zone.copyWith(label: ctrl.text.trim(), type: type),
                );
                Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    ctrl.dispose();
  }
}
