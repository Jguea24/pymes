import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

import '../../core/config/env.dart';
import '../../domain/entities/pedido_input_entity.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/carrito_viewmodel.dart';
import '../viewmodels/orders_viewmodel.dart';
import '../viewmodels/nav_viewmodel.dart';
import '../viewmodels/view_state.dart';
import 'ecommerce_shell_page.dart';

class CarritoPage extends StatefulWidget {
  const CarritoPage({super.key});

  @override
  State<CarritoPage> createState() => _CarritoPageState();
}

class _CarritoPageState extends State<CarritoPage> {
  Future<Position?> _getCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showMessage('Activa el GPS para continuar');
        return null;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _showMessage('Permite la ubicación para continuar');
        return null;
      }

      return Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (_) {
      _showMessage('No se pudo obtener la ubicación');
      return null;
    }
  }  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CarritoViewModel>().loadCarrito();
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _resolveImageUrl(String rawPath) {
    final raw = rawPath.trim();
    if (raw.isEmpty) {
      return '';
    }
    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      return raw;
    }
    if (raw.startsWith('/')) {
      return '${Env.baseUrl}$raw';
    }
    return '${Env.baseUrl}/$raw';
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CarritoViewModel>();
    final isLoading = vm.status == ViewStatus.loading;
    final hasItems = vm.carrito != null && vm.carrito!.items.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: const Text('Tu carrito'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        actions: [
          TextButton(
            onPressed: isLoading
                ? null
                : () {
                    _showMessage('Editar no implementado');
                  },
            child: const Text('Editar'),
          ),
        ],
      ),
      body: Column(
        children: [
          if (isLoading && vm.carrito != null)
            const LinearProgressIndicator(minHeight: 2),
          Expanded(child: _buildBody(vm)),
          if (hasItems)
            _CartSummary(
              subtotal: vm.carrito!.total,
              onCheckout: () async {
                final ordersVm = context.read<OrdersViewModel>();
                if (vm.carrito == null || vm.carrito!.items.isEmpty) {
                  _showMessage('No hay productos en el carrito');
                  return;
                }
                final authVm = context.read<AuthViewModel>();
                final user = authVm.currentUser;
                final position = await _getCurrentLocation();
                if (position == null) {
                  return;
                }
                final pedidoInput = PedidoInputEntity(
                  clienteNombre: user?.fullName ?? 'Cliente',
                  clienteTelefono: user?.phone ?? '',
                  direccion: user?.address ?? 'Entrega',
                  latitud: position.latitude,
                  longitud: position.longitude,
                  estado: 'PENDIENTE',
                  origenDireccion: user?.address ?? 'Ubicación actual',
                  origenLatitud: position.latitude,
                  origenLongitud: position.longitude,
                  notas: '',
                );
                final created = await ordersVm.createFromCart(
                  vm.carrito!,
                  pedidoInput: pedidoInput,
                );
                if (!created) {
                  _showMessage(ordersVm.error ?? 'No se pudo crear el pedido');
                  return;
                }
                await vm.vaciar();
                if (!mounted) {
                  return;
                }
                NavViewModel? navVm;
                try {
                  navVm = context.read<NavViewModel>();
                } catch (_) {
                  navVm = null;
                }
                if (navVm != null) {
                  navVm.setIndex(2);
                  if (Navigator.of(context).canPop()) {
                    Navigator.pop(context);
                  }
                  return;
                }
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute<void>(
                    builder: (context) => const EcommerceShellPage(initialIndex: 2),
                  ),
                  (route) => false,
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildBody(CarritoViewModel vm) {
    if (vm.status == ViewStatus.loading && vm.carrito == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (vm.status == ViewStatus.error && vm.carrito == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(vm.errorMessage ?? 'Error al cargar carrito'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: vm.loadCarrito,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    final carrito = vm.carrito;
    if (carrito == null || carrito.items.isEmpty) {
      return const Center(child: Text('Tu carrito esta vacio.'));
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      itemCount: carrito.items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        final item = carrito.items[index];
        final imageUrl = _resolveImageUrl(item.producto.foto ?? '');
        final hasImage = imageUrl.isNotEmpty;
        final price = item.precioUnitario;
        final subtotal = item.subtotal;
        final oldTotal = price * item.cantidad;
        final hasDiscount = subtotal < oldTotal - 0.01;
        final priceText = price.toStringAsFixed(2);
        final oldPriceText = oldTotal.toStringAsFixed(2);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Editar',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: const Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 12,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 78,
                    height: 78,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(22),
                      image: hasImage
                          ? DecorationImage(
                              image: NetworkImage(imageUrl),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: !hasImage
                        ? const Icon(Icons.fastfood, color: Color(0xFF94A3B8))
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.producto.nombre,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Text(
                              '\$ $priceText',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            const SizedBox(width: 6),
                            if (hasDiscount)
                              Text(
                                '\$ $oldPriceText',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: const Color(0xFF9CA3AF),
                                      decoration: TextDecoration.lineThrough,
                                    ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        if (hasDiscount)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFDE047),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '10% OFF',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                      ],
                    ),
                  ),
                  _QtyControl(
                    cantidad: item.cantidad,
                    onRemove: () async {
                      final success = await vm.quitar(
                        productoId: item.producto.id,
                        cantidad: item.cantidad,
                      );
                      if (!success) {
                        _showMessage(
                          vm.errorMessage ?? 'No se pudo quitar del carrito',
                        );
                      }
                    },
                    onDecrease: () async {
                      final success = await vm.quitar(
                        productoId: item.producto.id,
                        cantidad: 1,
                      );
                      if (!success) {
                        _showMessage(
                          vm.errorMessage ?? 'No se pudo quitar del carrito',
                        );
                      }
                    },
                    onIncrease: () async {
                      final success = await vm.agregar(
                        productoId: item.producto.id,
                        cantidad: 1,
                      );
                      if (!success) {
                        _showMessage(
                          vm.errorMessage ?? 'No se pudo agregar al carrito',
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _QtyControl extends StatelessWidget {
  const _QtyControl({
    required this.cantidad,
    required this.onRemove,
    required this.onDecrease,
    required this.onIncrease,
  });

  final int cantidad;
  final VoidCallback onRemove;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(999),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _QtyIcon(
            icon: Icons.delete_outline,
            onTap: onRemove,
          ),
          _QtyIcon(
            icon: Icons.remove,
            onTap: onDecrease,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              cantidad.toString(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          _QtyIcon(
            icon: Icons.add,
            onTap: onIncrease,
          ),
        ],
      ),
    );
  }
}

class _QtyIcon extends StatelessWidget {
  const _QtyIcon({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, size: 18),
      ),
    );
  }
}

class _CartSummary extends StatelessWidget {
  const _CartSummary({
    required this.subtotal,
    required this.onCheckout,
  });

  final double subtotal;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final totalText = subtotal.toStringAsFixed(2);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Subtotal',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              Text(
                '\$ $totalText',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFE11D48),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
            ),
            onPressed: onCheckout,
            child: const Text('Confirmar Pedido'),
          ),
        ],
      ),
    );
  }
}








