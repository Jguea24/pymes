import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/pedido_input_entity.dart';
import '../../domain/entities/pedido_quote_entity.dart';
import '../../domain/entities/pedido_quote_input_entity.dart';
import '../../domain/entities/route_entity.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/pedidos_viewmodel.dart';
import '../viewmodels/routes_viewmodel.dart';
import '../viewmodels/view_state.dart';
import '../widgets/route_card.dart';
import 'delivery_page.dart';

class RoutesPage extends StatefulWidget {
  const RoutesPage({super.key});

  @override
  State<RoutesPage> createState() => _RoutesPageState();
}

class _RoutesPageState extends State<RoutesPage> {
  static const double _originLatDefault = -0.2135;
  static const double _originLngDefault = -78.5007;
  static const double _destLatDefault = -0.2230;
  static const double _destLngDefault = -78.5155;

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _notesController = TextEditingController();
  final MapController _mapController = MapController();
  final Dio _routeDio = Dio(
    BaseOptions(
      baseUrl: 'https://router.project-osrm.org',
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 12),
    ),
  );

  int _selectedType = 0;
  double? _originLat;
  double? _originLng;
  double? _destLat;
  double? _destLng;
  String _originLabel = 'Ubicación actual';
  String _destLabel = 'Seleccionar destino';
  bool _awaitingDropoff = false;
  bool _isLocating = false;
  bool _isRouting = false;
  String? _routeError;
  List<LatLng> _routeLine = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RoutesViewModel>().loadRoutes();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  bool get _hasCoords {
    return _originLat != null &&
        _originLng != null &&
        _destLat != null &&
        _destLng != null;
  }

  LatLng get _mapCenter {
    final lat = _originLat ?? _originLatDefault;
    final lng = _originLng ?? _originLngDefault;
    return LatLng(lat, lng);
  }

  Future<void> _selectPickup() async {
    await _useCurrentLocation();
  }

  void _selectDropoff() {
    setState(() {
      _awaitingDropoff = true;
      _destLat = null;
      _destLng = null;
      _destLabel = 'Toca en el mapa para elegir';
      _routeLine = [];
      _routeError = null;
    });
    _showMessage('Toca en el mapa para seleccionar destino.');
  }

  void _handleMapTap(LatLng point) {
    setState(() {
      _awaitingDropoff = false;
      _destLat = point.latitude;
      _destLng = point.longitude;
      _destLabel = 'Destino seleccionado';
    });
    _fetchRouteIfReady();
  }

  Future<void> _useCurrentLocation() async {
    if (_isLocating) return;
    setState(() {
      _isLocating = true;
      _routeError = null;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showMessage('Activa el GPS para usar tu ubicación.');
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _showMessage('Permite la ubicación para continuar.');
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _originLat = position.latitude;
        _originLng = position.longitude;
        _originLabel = 'Ubicación actual';
      });
      _mapController.move(
        LatLng(position.latitude, position.longitude),
        14,
      );
      await _fetchRouteIfReady();
    } catch (_) {
      _showMessage('No se pudo obtener la ubicación.');
    } finally {
      if (mounted) {
        setState(() {
          _isLocating = false;
        });
      }
    }
  }

  Future<void> _fetchRouteIfReady() async {
    if (!_hasCoords) {
      setState(() {
        _routeLine = [];
      });
      return;
    }

    setState(() {
      _isRouting = true;
      _routeError = null;
    });

    try {
      final origin = '${_originLng!},${_originLat!}';
      final dest = '${_destLng!},${_destLat!}';
      final resp = await _routeDio.get(
        '/route/v1/driving/$origin;$dest',
        queryParameters: const {
          'overview': 'full',
          'geometries': 'geojson',
        },
      );
      final data = resp.data;
      final routesList = data is Map ? data['routes'] : null;
      final firstRoute = (routesList is List && routesList.isNotEmpty)
          ? routesList.first
          : null;
      final geometry = firstRoute is Map ? firstRoute['geometry'] : null;
      final coords = geometry is Map ? geometry['coordinates'] as List? : null;
      if (coords == null || coords.isEmpty) {
        throw Exception('Sin ruta');
      }

      final points = coords.map((raw) {
        final pair = raw as List;
        return LatLng(
          (pair[1] as num).toDouble(),
          (pair[0] as num).toDouble(),
        );
      }).toList();

      setState(() {
        _routeLine = points;
      });

      if (points.isNotEmpty) {
        final bounds = LatLngBounds.fromPoints(points);
        _mapController.fitCamera(
          CameraFit.bounds(
            bounds: bounds,
            padding: const EdgeInsets.all(60),
          ),
        );
      }
    } catch (_) {
      setState(() {
        _routeLine = [];
        _routeError = 'No se pudo calcular la ruta.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isRouting = false;
        });
      }
    }
  }
  Future<void> _quoteEnvio(PedidosViewModel vm) async {
    if (!_hasCoords) {
      _showMessage('Selecciona origen y destino para cotizar.');
      return;
    }

    final input = PedidoQuoteInputEntity(
      origenLatitud: _originLat!,
      origenLongitud: _originLng!,
      destinoLatitud: _destLat!,
      destinoLongitud: _destLng!,
    );

    final success = await vm.quotePedido(input);
    if (success) {
      _showMessage('Cotización lista.');
    }
  }

  Future<void> _crearPedido(PedidosViewModel vm) async {
    if (!_hasCoords) {
      _showMessage('Selecciona origen y destino.');
      return;
    }
    final nombre = _nameController.text.trim();
    final telefono = _phoneController.text.trim();
    if (nombre.isEmpty || telefono.isEmpty) {
      _showMessage('Completa nombre y teléfono.');
      return;
    }

    final input = PedidoInputEntity(
      clienteNombre: nombre,
      clienteTelefono: telefono,
      origenDireccion: _originLabel,
      origenLatitud: _originLat,
      origenLongitud: _originLng,
      direccion: _destLabel,
      latitud: _destLat ?? 0,
      longitud: _destLng ?? 0,
      estado: 'PENDIENTE',
      notas: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
    );

    final success = await vm.createPedido(input);
    if (success) {
      _showMessage('Pedido creado correctamente.');
      vm.clearQuote();
    }
  }

  String _routeTitle(RouteEntity route) {
    final code = route.code?.trim();
    if (code != null && code.isNotEmpty) {
      return code;
    }
    final name = route.name?.trim();
    if (name != null && name.isNotEmpty) {
      return name;
    }
    if (route.id.isNotEmpty) {
      final maxLen = route.id.length.clamp(1, 6).toInt();
      return 'Ruta ${route.id.substring(0, maxLen)}';
    }
    return 'Ruta';
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final routesVm = context.watch<RoutesViewModel>();
    final pedidosVm = context.watch<PedidosViewModel>();
    final authVm = context.watch<AuthViewModel>();
    final user = authVm.currentUser;
    final role = (user?.role ?? '').toLowerCase();
    final canManageRoutes = (user?.isStaff ?? false) || role.contains('admin');

    final originPoint = _originLat != null && _originLng != null
        ? LatLng(_originLat!, _originLng!)
        : null;
    final destPoint = _destLat != null && _destLng != null
        ? LatLng(_destLat!, _destLng!)
        : null;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F6FB),
      body: Stack(
        children: [
          _MapBackdrop(
            center: _mapCenter,
            controller: _mapController,
            origin: originPoint,
            destination: destPoint,
            routeLine: _routeLine,
            onTap: _handleMapTap,
          ),
          Positioned(
            right: 18,
            top: MediaQuery.of(context).padding.top + 10,
            child: _MapButton(
              onPressed: () => _useCurrentLocation(),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _EnviosHeader(
                  title: 'Nuevo Envío',
                  subtitle: user?.displayName ?? 'Usuario',
                ),
                const SizedBox(height: 120),
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(28),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x14000000),
                          blurRadius: 20,
                          offset: Offset(0, -6),
                        ),
                      ],
                    ),
                    child: RefreshIndicator(
                      onRefresh: routesVm.loadRoutes,
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                        children: [
                          const _SheetHandle(),
                          const SizedBox(height: 12),
                          Text(
                            'Nuevo Envío',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 14),
                          _PickupDeliveryCard(
                            pickupLabel: _originLabel,
                            deliveryLabel: _destLabel,
                            onPickupTap: () => _selectPickup(),
                            onDeliveryTap: _selectDropoff,
                            onSwap: () {
                              if (!_hasCoords) return;
                              setState(() {
                                final tempLat = _originLat;
                                final tempLng = _originLng;
                                final tempLabel = _originLabel;
                                _originLat = _destLat;
                                _originLng = _destLng;
                                _originLabel = _destLabel;
                                _destLat = tempLat;
                                _destLng = tempLng;
                                _destLabel = tempLabel;
                              });
                              _fetchRouteIfReady();
                            },
                          ),
                          if (_isLocating || _isRouting || _routeError != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  if (_isLocating)
                                    const _StatusPill(
                                      label: 'Buscando ubicación',
                                      color: Color(0xFF0EA5E9),
                                    ),
                                  if (_isRouting)
                                    const _StatusPill(
                                      label: 'Calculando ruta',
                                      color: Color(0xFF22A8F2),
                                    ),
                                  if (_routeError != null)
                                    _StatusPill(
                                      label: _routeError!,
                                      color: const Color(0xFFEF4444),
                                    ),
                                ],
                              ),
                            ),
                          const SizedBox(height: 18),
                          const _SectionTitle('¿Qué envías?'),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              _SendTypeChip(
                                label: 'Paquete',
                                icon: Icons.inventory_2_outlined,
                                selected: _selectedType == 0,
                                onTap: () => setState(() => _selectedType = 0),
                              ),
                              _SendTypeChip(
                                label: 'Docs',
                                icon: Icons.description_outlined,
                                selected: _selectedType == 1,
                                onTap: () => setState(() => _selectedType = 1),
                              ),
                              _SendTypeChip(
                                label: 'Llaves',
                                icon: Icons.vpn_key_outlined,
                                selected: _selectedType == 2,
                                onTap: () => setState(() => _selectedType = 2),
                              ),
                              _SendTypeChip(
                                label: 'Otro',
                                icon: Icons.help_outline,
                                selected: _selectedType == 3,
                                onTap: () => setState(() => _selectedType = 3),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          const _SectionTitle('¿Quién recibe el paquete?'),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: _InputField(
                                  controller: _nameController,
                                  hintText: 'Nombres',
                                  prefixIcon: Icons.person_outline,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _InputField(
                                  controller: _phoneController,
                                  hintText: '+593 Teléfono',
                                  prefixIcon: Icons.phone_outlined,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _InputField(
                            controller: _notesController,
                            hintText: 'Instrucciones (Opcional)',
                            prefixIcon: Icons.edit_note_outlined,
                          ),
                          const SizedBox(height: 12),
                          InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () {},
                            child: Row(
                              children: [
                                const Icon(Icons.add_circle_outline),
                                const SizedBox(width: 8),
                                Text(
                                  'Servicios Adicionales',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF22A8F2),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            onPressed: pedidosVm.quoteStatus == ViewStatus.loading
                                ? null
                                : () => _quoteEnvio(pedidosVm),
                            child: pedidosVm.quoteStatus == ViewStatus.loading
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text('Cotizar Envío'),
                          ),
                          if (pedidosVm.quoteStatus == ViewStatus.error)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                pedidosVm.quoteErrorMessage ??
                                    'No se pudo cotizar.',
                                style: const TextStyle(color: Colors.red),
                              ),
                            ),
                          if (pedidosVm.quote != null)
                            _QuoteCard(quote: pedidosVm.quote!),
                          if (pedidosVm.quote != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: FilledButton(
                                onPressed: pedidosVm.status == ViewStatus.loading
                                    ? null
                                    : () => _crearPedido(pedidosVm),
                                child: pedidosVm.status == ViewStatus.loading
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Text('Crear pedido'),
                              ),
                            ),
                          const SizedBox(height: 22),
                          const _SectionTitle('Rutas asignadas'),
                          const SizedBox(height: 10),
                          _RoutesSection(
                            routesVm: routesVm,
                            canManageRoutes: canManageRoutes,
                            onTapRoute: (route) {
                              Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                  builder: (context) => DeliveryPage(route: route),
                                ),
                              );
                            },
                            routeTitle: _routeTitle,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MapBackdrop extends StatelessWidget {
  const _MapBackdrop({
    required this.center,
    required this.controller,
    required this.onTap,
    this.origin,
    this.destination,
    this.routeLine = const [],
  });

  final LatLng center;
  final MapController controller;
  final LatLng? origin;
  final LatLng? destination;
  final List<LatLng> routeLine;
  final ValueChanged<LatLng> onTap;

  @override
  Widget build(BuildContext context) {
    final markers = <Marker>[
      if (origin != null)
        Marker(
          point: origin!,
          width: 40,
          height: 40,
          child: const _MapPin(
            color: Color(0xFF22A8F2),
            icon: Icons.my_location,
          ),
        ),
      if (destination != null)
        Marker(
          point: destination!,
          width: 40,
          height: 40,
          child: const _MapPin(
            color: Color(0xFFEF4444),
            icon: Icons.location_on,
          ),
        ),
    ];

    return Stack(
      children: [
        FlutterMap(
          mapController: controller,
          options: MapOptions(
            initialCenter: center,
            initialZoom: 12,
            onTap: (_, point) => onTap(point),
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all,
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'pymes',
            ),
            if (routeLine.isNotEmpty)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: routeLine,
                    strokeWidth: 4,
                    color: const Color(0xFF22A8F2),
                  ),
                ],
              ),
            if (markers.isNotEmpty) MarkerLayer(markers: markers),
            const RichAttributionWidget(
              attributions: [
                TextSourceAttribution('© OpenStreetMap contributors'),
              ],
            ),
          ],
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    Colors.transparent,
                    Colors.white.withOpacity(0.65),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MapPin extends StatelessWidget {
  const _MapPin({
    required this.color,
    required this.icon,
  });

  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Icon(icon, color: color, size: 18),
      ),
    );
  }
}

class _MapButton extends StatelessWidget {
  const _MapButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 6,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onPressed,
        child: const Padding(
          padding: EdgeInsets.all(10),
          child: Icon(Icons.map_outlined, color: Color(0xFF22A8F2)),
        ),
      ),
    );
  }
}

class _EnviosHeader extends StatelessWidget {
  const _EnviosHeader({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.white.withOpacity(0.35),
            child: const Icon(Icons.person, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white.withOpacity(0.8),
                      ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 46,
        height: 5,
        decoration: BoxDecoration(
          color: const Color(0xFFE2E8F0),
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}

class _PickupDeliveryCard extends StatelessWidget {
  const _PickupDeliveryCard({
    required this.pickupLabel,
    required this.deliveryLabel,
    required this.onPickupTap,
    required this.onDeliveryTap,
    required this.onSwap,
  });

  final String pickupLabel;
  final String deliveryLabel;
  final VoidCallback onPickupTap;
  final VoidCallback onDeliveryTap;
  final VoidCallback onSwap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F6FA),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Column(
            children: [
              _LocationDot(
                color: const Color(0xFF22A8F2),
                icon: Icons.my_location,
              ),
              Container(
                width: 2,
                height: 36,
                margin: const EdgeInsets.symmetric(vertical: 6),
                color: const Color(0xFFCBD5F5),
              ),
              _LocationDot(
                color: const Color(0xFFEF4444),
                icon: Icons.location_on,
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              children: [
                _LocationTile(
                  title: 'RECOGIDA',
                  subtitle: pickupLabel,
                  onTap: onPickupTap,
                ),
                const SizedBox(height: 10),
                _LocationTile(
                  title: 'ENTREGA',
                  subtitle: deliveryLabel,
                  onTap: onDeliveryTap,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Material(
            color: Colors.white,
            elevation: 2,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: onSwap,
              borderRadius: BorderRadius.circular(14),
              child: const Padding(
                padding: EdgeInsets.all(10),
                child: Icon(Icons.swap_vert, color: Color(0xFF64748B)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationDot extends StatelessWidget {
  const _LocationDot({required this.color, required this.icon});

  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: color.withOpacity(0.18),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: 18),
    );
  }
}

class _LocationTile extends StatelessWidget {
  const _LocationTile({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: const Color(0xFF94A3B8),
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFF94A3B8)),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
class _SendTypeChip extends StatelessWidget {
  const _SendTypeChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = selected ? const Color(0xFFE0F2FE) : Colors.white;
    final border = selected ? const Color(0xFF22A8F2) : const Color(0xFFE2E8F0);
    final color = selected ? const Color(0xFF22A8F2) : const Color(0xFF64748B);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 84,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: border),
        ),
        child: Column(
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  const _InputField({
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
  });

  final TextEditingController controller;
  final String hintText;
  final IconData prefixIcon;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: Icon(prefixIcon, color: const Color(0xFF94A3B8)),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF22A8F2)),
        ),
      ),
    );
  }
}

class _QuoteCard extends StatelessWidget {
  const _QuoteCard({required this.quote});

  final PedidoQuoteEntity quote;

  @override
  Widget build(BuildContext context) {
    final totalText = quote.total?.toStringAsFixed(2) ?? '--';
    final currency = quote.currency ?? 'USD';

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F9FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFBAE6FD)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Total estimado',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          Text(
            '$currency $totalText',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: const Color(0xFF0369A1),
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}

class _RoutesSection extends StatelessWidget {
  const _RoutesSection({
    required this.routesVm,
    required this.canManageRoutes,
    required this.onTapRoute,
    required this.routeTitle,
  });

  final RoutesViewModel routesVm;
  final bool canManageRoutes;
  final ValueChanged<RouteEntity> onTapRoute;
  final String Function(RouteEntity) routeTitle;

  @override
  Widget build(BuildContext context) {
    if (routesVm.status == ViewStatus.loading && routesVm.routes.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (routesVm.status == ViewStatus.error && routesVm.routes.isEmpty) {
      return Column(
        children: [
          Text(routesVm.errorMessage ?? 'Error cargando rutas'),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: routesVm.loadRoutes,
            child: const Text('Reintentar'),
          ),
        ],
      );
    }

    if (routesVm.routes.isEmpty) {
      return const Text('No hay rutas registradas.');
    }

    return Column(
      children: [
        ...routesVm.routes.map(
          (route) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: RouteCard(
              route: route,
              canManageRoutes: canManageRoutes,
              onTap: () => onTapRoute(route),
              onEdit: null,
              onDelete: null,
              onMoreActions: null,
            ),
          ),
        ),
      ],
    );
  }
}

























