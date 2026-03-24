import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/delivery_proof_input_entity.dart';
import '../../domain/entities/route_entity.dart';
import '../viewmodels/deliveries_viewmodel.dart';
import '../viewmodels/view_state.dart';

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
    });
  }

  Future<void> _updateStatus({
    required int deliveryPointId,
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

    _showMessage('Estado actualizado');
  }

  Future<void> _uploadProof({required int deliveryPointId}) async {
    final image = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 75,
    );

    if (image == null || !mounted) {
      return;
    }

    final now = DateTime.now();
    final vm = context.read<DeliveriesViewModel>();

    await vm.uploadProof(
      DeliveryProofInputEntity(
        deliveryPointId: deliveryPointId,
        status: 'delivered',
        imagePath: image.path,
        offlineId: 'proof-$deliveryPointId-${now.millisecondsSinceEpoch}',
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

    _showMessage('Evidencia enviada');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DeliveriesViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: Text('Entregas ${widget.route.code}'),
      ),
      body: Column(
        children: [
          if (vm.actionStatus == ViewStatus.loading)
            const LinearProgressIndicator(minHeight: 2),
          Expanded(child: _buildContent(vm)),
        ],
      ),
    );
  }

  Widget _buildContent(DeliveriesViewModel vm) {
    if (vm.fetchStatus == ViewStatus.loading && vm.deliveryPoints.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (vm.fetchStatus == ViewStatus.error && vm.deliveryPoints.isEmpty) {
      return Center(
        child: Text(vm.errorMessage ?? 'Error al cargar puntos de entrega'),
      );
    }

    if (vm.deliveryPoints.isEmpty) {
      return const Center(child: Text('No hay puntos de entrega para esta ruta'));
    }

    return RefreshIndicator(
      onRefresh: () => vm.loadForRoute(widget.route.id),
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, index) {
          final point = vm.deliveryPoints[index];
          return Card(
            child: ListTile(
              title: Text(point.customerName),
              subtitle: Text('${point.address}\nEstado: ${point.status}'),
              isThreeLine: true,
              trailing: Wrap(
                spacing: 4,
                children: [
                  IconButton(
                    tooltip: 'Marcar entregado',
                    icon: const Icon(Icons.check_circle_outline),
                    onPressed: () {
                      _updateStatus(
                        deliveryPointId: point.id,
                        status: 'delivered',
                      );
                    },
                  ),
                  IconButton(
                    tooltip: 'Marcar fallido',
                    icon: const Icon(Icons.cancel_outlined),
                    onPressed: () {
                      _updateStatus(
                        deliveryPointId: point.id,
                        status: 'failed',
                      );
                    },
                  ),
                  IconButton(
                    tooltip: 'Subir evidencia',
                    icon: const Icon(Icons.camera_alt_outlined),
                    onPressed: () => _uploadProof(deliveryPointId: point.id),
                  ),
                ],
              ),
            ),
          );
        },
        separatorBuilder: (_, index) => const SizedBox(height: 10),
        itemCount: vm.deliveryPoints.length,
      ),
    );
  }
}


