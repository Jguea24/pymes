
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../domain/entities/delivery_point_entity.dart';
import '../../domain/entities/delivery_proof_input_entity.dart';
import '../../domain/entities/route_entity.dart';
import '../../domain/entities/tracking_entity.dart';
import '../viewmodels/deliveries_viewmodel.dart';
import '../viewmodels/tracking_viewmodel.dart';
import '../viewmodels/view_state.dart';

enum _DeliveryAction { markDelivered, markFailed, uploadProof }

class DeliveryPage extends StatefulWidget {
  const DeliveryPage({
    super.key,
    required this.route,
  });

  final RouteEntity route;

  @override
  State<DeliveryPage> createState() => _DeliveryPageState();
}

class _DeliveryPageState extends State<DeliveryPage> {
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DeliveriesViewModel>().loadForRoute(widget.route.id);
      final trackingVm = context.read<TrackingViewModel>();
      final driverId = widget.route.driverId;
      if (driverId != null && driverId.trim().isNotEmpty) {
        trackingVm.prepareForDriver(driverId);
        trackingVm.startAutoSync(interval: const Duration(seconds: 25));
        trackingVm.startRealtimeMapUpdates(interval: const Duration(seconds: 8));
      }
    });
  }

  @override
  void dispose() {
    final trackingVm = context.read<TrackingViewModel>();
    trackingVm.stopAutoSync();
    trackingVm.stopRealtimeMapUpdates();
    trackingVm.stopLiveTracking();
    super.dispose();
  }

  Future<void> _updateStatus({
    required String deliveryPointId,
    required String status,
  }) async {
    final vm = context.read<DeliveriesViewModel>();
    await vm.updateStatus(deliveryPointId: deliveryPointId, status: status);

    if (!mounted) {
      return;
    }

    if (vm.actionStatus == ViewStatus.error) {
      _showMessage(vm.errorMessage ?? 'No se pudo actualizar estado');
      return;
    }

    _showMessage('Estado actualizado a "$status"');
  }

  Future<void> _uploadProofForPoint(DeliveryPointEntity point) async {
    final source = await _pickImageSource();
    if (source == null || !mounted) {
      return;
    }

    final image = await _picker.pickImage(
      source: source,
      imageQuality: 75,
    );

    if (image == null || !mounted) {
      return;
    }

    final status = await _pickProofStatus(initialStatus: point.status);
    if (status == null || !mounted) {
      return;
    }

    final now = DateTime.now();
    final vm = context.read<DeliveriesViewModel>();

    await vm.uploadProof(
      DeliveryProofInputEntity(
        deliveryPointId: point.id,
        status: status,
        imagePath: image.path,
        offlineId: 'proof-${point.id}-${now.millisecondsSinceEpoch}',
        syncedFromOffline: false,
        deviceRecordedAt: now,
      ),
    );

    if (!mounted) {
      return;
    }

    if (vm.actionStatus == ViewStatus.error) {
      _showMessage(vm.errorMessage ?? 'No se pudo subir evidencia');
      return;
    }

    _showMessage('Evidencia enviada correctamente');
  }

  Future<void> _openTrackingDialog() async {
    final latController = TextEditingController();
    final lonController = TextEditingController();
    final trackingVm = context.read<TrackingViewModel>();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Registrar tracking manual'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: latController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Latitud',
                  hintText: '-0.2135',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: lonController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Longitud',
                  hintText: '-78.5012',
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () {
                    latController.text = '-0.2135';
                    lonController.text = '-78.5012';
                  },
                  child: const Text('Usar coordenadas de ejemplo'),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                final lat = double.tryParse(latController.text.trim());
                final lon = double.tryParse(lonController.text.trim());
                if (lat == null || lon == null) {
                  _showMessage('Coordenadas invalidas.');
                  return;
                }

                final driverId = widget.route.driverId;
                if (driverId == null || driverId.trim().isEmpty) {
                  _showMessage('La ruta no tiene repartidor asignado.');
                  return;
                }

                Navigator.pop(dialogContext);

                final message = await trackingVm.createTrackingPoint(
                  driverId: driverId,
                  latitude: lat,
                  longitude: lon,
                );

                if (!mounted) {
                  return;
                }

                _showMessage(message);
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );

    latController.dispose();
    lonController.dispose();
  }

  Future<void> _toggleLiveTracking() async {
    final trackingVm = context.read<TrackingViewModel>();
    if (trackingVm.liveTrackingEnabled) {
      final message = trackingVm.stopLiveTracking();
      if (!mounted) {
        return;
      }
      _showMessage(message);
      return;
    }

    final driverId = widget.route.driverId;
    if (driverId == null || driverId.trim().isEmpty) {
      _showMessage('La ruta no tiene repartidor asignado.');
      return;
    }

    await trackingVm.prepareForDriver(driverId);

    final interval = await _pickLiveTrackingInterval();
    if (interval == null) {
      return;
    }

    final message = await trackingVm.startLiveTracking(interval: interval);
    if (!mounted) {
      return;
    }
    _showMessage(message);
  }

  Future<Duration?> _pickLiveTrackingInterval() {
    const intervals = <int>[10, 20, 30, 60];

    return showModalBottomSheet<Duration>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              const Text(
                'Intervalo de tracking GPS',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              ...intervals.map(
                (seconds) => ListTile(
                  leading: const Icon(Icons.timer_outlined),
                  title: Text('Cada $seconds segundos'),
                  onTap: () => Navigator.pop(context, Duration(seconds: seconds)),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Future<void> _syncPendingTracking() async {
    final trackingVm = context.read<TrackingViewModel>();
    final message = await trackingVm.syncPending();
    if (!mounted) {
      return;
    }
    _showMessage(message);
  }

  Future<ImageSource?> _pickImageSource() {
    return showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Tomar foto'),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Elegir de galeria'),
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<String?> _pickProofStatus({required String initialStatus}) {
    const statuses = ['ENTREGADO', 'FALLIDO', 'PENDIENTE'];
    final selected = statuses.contains(initialStatus.toUpperCase())
        ? initialStatus.toUpperCase()
        : 'ENTREGADO';

    return showModalBottomSheet<String>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    'Estado para la evidencia',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 8),
                ...statuses.map(
                  (status) => ListTile(
                    title: Text(status),
                    trailing: status == selected
                        ? const Icon(Icons.check_circle_outline)
                        : null,
                    onTap: () => Navigator.pop(context, status),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleAction(
    DeliveryPointEntity point,
    _DeliveryAction action,
  ) async {
    switch (action) {
      case _DeliveryAction.markDelivered:
        await _updateStatus(deliveryPointId: point.id, status: 'ENTREGADO');
        break;
      case _DeliveryAction.markFailed:
        await _updateStatus(deliveryPointId: point.id, status: 'FALLIDO');
        break;
      case _DeliveryAction.uploadProof:
        await _uploadProofForPoint(point);
        break;
    }
  }

  Color _statusColor(BuildContext context, String status) {
    switch (status.toUpperCase()) {
      case 'ENTREGADO':
        return Colors.green.shade700;
      case 'FALLIDO':
        return Colors.red.shade700;
      case 'PENDIENTE':
      default:
        return Theme.of(context).colorScheme.secondary;
    }
  }

  String _formatTime(DateTime? dateTime) {
    if (dateTime == null) {
      return '--';
    }
    final local = dateTime.toLocal();
    final h = local.hour.toString().padLeft(2, '0');
    final m = local.minute.toString().padLeft(2, '0');
    final s = local.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DeliveriesViewModel>();
    final trackingVm = context.watch<TrackingViewModel>();

    final routeLabel = (widget.route.code?.trim().isNotEmpty == true)
        ? widget.route.code!.trim()
        : (widget.route.name?.trim().isNotEmpty == true
            ? widget.route.name!.trim()
            : widget.route.id);

    return Scaffold(
      appBar: AppBar(
        title: Text('Entregas $routeLabel'),

        actions: [
          IconButton(
            tooltip: 'Registrar tracking manual',
            onPressed: _openTrackingDialog,
            icon: const Icon(Icons.add_location_alt_outlined),
          ),
          IconButton(
            tooltip: trackingVm.liveTrackingEnabled
                ? 'Detener tracking GPS'
                : 'Iniciar tracking GPS',
            onPressed: _toggleLiveTracking,
            icon: Icon(
              trackingVm.liveTrackingEnabled
                  ? Icons.gps_off_outlined
                  : Icons.gps_fixed,
            ),
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                tooltip: 'Sincronizar tracking',
                onPressed: trackingVm.syncStatus == ViewStatus.loading
                    ? null
                    : _syncPendingTracking,
                icon: const Icon(Icons.sync_outlined),
              ),
              if (trackingVm.pendingCount > 0)
                Positioned(
                  right: 10,
                  top: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: Colors.red.shade700,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: const BoxConstraints(minWidth: 16),
                    child: Text(
                      trackingVm.pendingCount.toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          if (vm.actionStatus == ViewStatus.loading ||
              trackingVm.syncStatus == ViewStatus.loading)
            const LinearProgressIndicator(minHeight: 2),
          Expanded(child: _buildContent(vm, trackingVm)),
        ],
      ),
    );
  }

  Widget _buildContent(DeliveriesViewModel vm, TrackingViewModel trackingVm) {
    if (vm.fetchStatus == ViewStatus.loading && vm.deliveryPoints.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (vm.fetchStatus == ViewStatus.error && vm.deliveryPoints.isEmpty) {
      return ListView(
        children: [
          const SizedBox(height: 100),
          Center(
            child: Text(vm.errorMessage ?? 'Error al cargar paradas'),
          ),
          const SizedBox(height: 8),
          Center(
            child: FilledButton(
              onPressed: () => vm.loadForRoute(widget.route.id),
              child: const Text('Reintentar'),
            ),
          ),
        ],
      );
    }

    if (vm.deliveryPoints.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 120),
          Center(child: Text('No hay paradas para esta ruta.')),
        ],
      );
    }

    final delivered =
        vm.deliveryPoints.where((point) => point.status.toUpperCase() == 'ENTREGADO').length;
    final failed =
        vm.deliveryPoints.where((point) => point.status.toUpperCase() == 'FALLIDO').length;
    final pending = vm.deliveryPoints.length - delivered - failed;

    return RefreshIndicator(
      onRefresh: () => vm.loadForRoute(widget.route.id),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _RealtimeMapCard(trackingVm: trackingVm),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _CounterBadge(label: 'Total', value: vm.deliveryPoints.length),
                  _CounterBadge(label: 'Pendientes', value: pending),
                  _CounterBadge(label: 'Entregadas', value: delivered),
                  _CounterBadge(label: 'Fallidas', value: failed),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              dense: true,
              leading: Icon(
                trackingVm.liveTrackingEnabled
                    ? Icons.gps_fixed
                    : Icons.gps_not_fixed,
              ),
              title: Text(
                trackingVm.liveTrackingEnabled
                    ? 'Tracking GPS en vivo activo'
                    : 'Tracking GPS en vivo inactivo',
              ),
              subtitle: Text(
                'Intervalo ${trackingVm.liveTrackingEverySeconds}s | Ultima captura ${_formatTime(trackingVm.lastLiveTrackingAt)}',
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              dense: true,
              leading: const Icon(Icons.map_outlined),
              title: const Text('Mapa en tiempo real'),
              subtitle: Text(
                'Refresco cada ${trackingVm.realtimeMapEverySeconds}s | Ultimo refresh ${_formatTime(trackingVm.lastMapRefreshAt)}',
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              dense: true,
              leading: const Icon(Icons.sync_problem_outlined),
              title: const Text('Tracking pendiente de sincronizar'),
              subtitle: Text('Auto-sync cada ${trackingVm.autoSyncEverySeconds}s'),
              trailing: Text(
                trackingVm.pendingCount.toString(),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 12),
          ...vm.deliveryPoints.map((point) {
            final color = _statusColor(context, point.status);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  title: Text(point.customerName),
                  subtitle: Text('${point.address}\nEstado: ${point.status}'),
                  isThreeLine: true,
                  leading: CircleAvatar(
                    backgroundColor: color.withOpacity(0.12),
                    child: Icon(Icons.location_on_outlined, color: color),
                  ),
                  trailing: PopupMenuButton<_DeliveryAction>(
                    onSelected: (action) => _handleAction(point, action),
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: _DeliveryAction.markDelivered,
                        child: Text('Marcar entregado'),
                      ),
                      PopupMenuItem(
                        value: _DeliveryAction.markFailed,
                        child: Text('Marcar fallido'),
                      ),
                      PopupMenuItem(
                        value: _DeliveryAction.uploadProof,
                        child: Text('Subir evidencia'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _RealtimeMapCard extends StatelessWidget {
  const _RealtimeMapCard({required this.trackingVm});

  final TrackingViewModel trackingVm;

  @override
  Widget build(BuildContext context) {
    final sorted = trackingVm.trackingEvents.toList()
      ..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));

    if (sorted.isEmpty) {
      return Card(
        child: SizedBox(
          height: 220,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.map_outlined, size: 32),
                SizedBox(height: 8),
                Text('Aun no hay puntos de tracking para dibujar el mapa.'),
              ],
            ),
          ),
        ),
      );
    }

    final limited = sorted.length > 150
        ? sorted.sublist(sorted.length - 150)
        : sorted;

    final polylinePoints = limited
        .map((point) => LatLng(point.latitude, point.longitude))
        .toList();

    final last = limited.last;
    final center = LatLng(last.latitude, last.longitude);

    final markers = <Marker>[];
    for (var i = 0; i < limited.length; i++) {
      final point = limited[i];
      final isLast = i == limited.length - 1;
      markers.add(
        Marker(
          width: isLast ? 40 : 24,
          height: isLast ? 40 : 24,
          point: LatLng(point.latitude, point.longitude),
          child: Icon(
            isLast ? Icons.my_location : Icons.circle,
            color: isLast ? Colors.red.shade700 : Colors.blue.shade700,
            size: isLast ? 24 : 10,
          ),
        ),
      );
    }

    final keySeed = '${limited.length}-${last.recordedAt.millisecondsSinceEpoch}';

    return Card(
      child: SizedBox(
        height: 260,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              FlutterMap(
                key: ValueKey(keySeed),
                options: MapOptions(
                  initialCenter: center,
                  initialZoom: 15,
                  minZoom: 3,
                  maxZoom: 19,
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.pymes.delivery',
                  ),
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: polylinePoints,
                        color: Theme.of(context).colorScheme.primary,
                        strokeWidth: 4,
                      ),
                    ],
                  ),
                  MarkerLayer(markers: markers),
                ],
              ),
              const Positioned(
                right: 6,
                bottom: 4,
                child: _MapAttribution(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MapAttribution extends StatelessWidget {
  const _MapAttribution();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Text(
        '(c) OpenStreetMap',
        style: TextStyle(fontSize: 9, color: Color(0xFF475569)),
      ),
    );
  }
}

class _CounterBadge extends StatelessWidget {
  const _CounterBadge({
    required this.label,
    required this.value,
  });

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          '$value',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
