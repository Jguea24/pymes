import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/route_entity.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/routes_viewmodel.dart';
import '../viewmodels/view_state.dart';
import 'delivery_page.dart';

class RoutesPage extends StatefulWidget {
  const RoutesPage({super.key});

  @override
  State<RoutesPage> createState() => _RoutesPageState();
}

class _RoutesPageState extends State<RoutesPage> {
  static const List<String> _routeStatuses = [
    'pending',
    'in_progress',
    'completed',
    'cancelled',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RoutesViewModel>().loadRoutes();
    });
  }

  Future<void> _openCreateRouteDialog(BuildContext context) async {
    final codeController = TextEditingController();
    final nameController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Nueva ruta'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: codeController,
                decoration: const InputDecoration(labelText: 'Codigo'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Nombre'),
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
                final code = codeController.text.trim();
                final name = nameController.text.trim();
                if (code.isEmpty || name.isEmpty) {
                  _showMessage('Completa codigo y nombre.');
                  return;
                }

                final success = await context.read<RoutesViewModel>().createRoute(
                  code: code,
                  name: name,
                );

                if (!context.mounted) {
                  return;
                }

                if (success) {
                  Navigator.pop(dialogContext);
                  _showMessage('Ruta creada correctamente.');
                } else {
                  _showMessage(
                    context.read<RoutesViewModel>().errorMessage ??
                        'No se pudo crear la ruta.',
                  );
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );

    codeController.dispose();
    nameController.dispose();
  }

  Future<void> _openEditRouteDialog(RouteEntity route) async {
    final codeController = TextEditingController(text: route.code);
    final nameController = TextEditingController(text: route.name);
    String selectedStatus = route.status;

    if (!_routeStatuses.contains(selectedStatus)) {
      selectedStatus = _routeStatuses.first;
    }

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('Editar ruta'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: codeController,
                    decoration: const InputDecoration(labelText: 'Codigo'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Nombre'),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: selectedStatus,
                    items: _routeStatuses
                        .map(
                          (status) => DropdownMenuItem<String>(
                            value: status,
                            child: Text(status),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value == null) {
                        return;
                      }
                      setStateDialog(() {
                        selectedStatus = value;
                      });
                    },
                    decoration: const InputDecoration(labelText: 'Estado'),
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
                    final code = codeController.text.trim();
                    final name = nameController.text.trim();
                    if (code.isEmpty || name.isEmpty) {
                      _showMessage('Completa codigo y nombre.');
                      return;
                    }

                    final success = await context.read<RoutesViewModel>().updateRoute(
                      id: route.id,
                      code: code,
                      name: name,
                      status: selectedStatus,
                    );

                    if (!context.mounted) {
                      return;
                    }

                    if (success) {
                      Navigator.pop(dialogContext);
                      _showMessage('Ruta actualizada correctamente.');
                    } else {
                      _showMessage(
                        context.read<RoutesViewModel>().errorMessage ??
                            'No se pudo actualizar la ruta.',
                      );
                    }
                  },
                  child: const Text('Actualizar'),
                ),
              ],
            );
          },
        );
      },
    );

    codeController.dispose();
    nameController.dispose();
  }

  Future<void> _confirmDeleteRoute(RouteEntity route) async {
    final routesVm = context.read<RoutesViewModel>();

    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Eliminar ruta'),
          content: Text('Se eliminara ${route.code} - ${route.name}. Continuar?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (accepted != true || !mounted) {
      return;
    }

    final success = await routesVm.deleteRoute(route.id);
    if (!mounted) {
      return;
    }

    if (success) {
      _showMessage('Ruta eliminada.');
    } else {
      _showMessage(routesVm.errorMessage ?? 'No se pudo eliminar la ruta.');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final routesVm = context.watch<RoutesViewModel>();
    final authVm = context.watch<AuthViewModel>();
    final user = authVm.currentUser;
    final roleText = user?.role?.trim();
    final hasRole = roleText != null && roleText.isNotEmpty;
    final emailText = user?.email.trim();
    final hasEmail = emailText != null && emailText.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: user != null ? 88 : kToolbarHeight,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Rutas'),
            if (user != null)
              Text(
                hasRole ? '${user.fullName} | $roleText' : user.fullName,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            if (hasEmail)
              Text(
                emailText,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => _openCreateRouteDialog(context),
            icon: const Icon(Icons.add_road),
            tooltip: 'Crear ruta',
          ),
          IconButton(
            onPressed: () => authVm.logout(),
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesion',
          ),
        ],
      ),
      body: Column(
        children: [
          if (routesVm.status == ViewStatus.loading && routesVm.routes.isNotEmpty)
            const LinearProgressIndicator(minHeight: 2),
          Expanded(
            child: RefreshIndicator(
              onRefresh: routesVm.loadRoutes,
              child: _buildBody(context, routesVm),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: routesVm.loadRoutes,
        child: const Icon(Icons.refresh),
      ),
    );
  }

  Widget _buildBody(BuildContext context, RoutesViewModel routesVm) {
    if (routesVm.status == ViewStatus.loading && routesVm.routes.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (routesVm.status == ViewStatus.error && routesVm.routes.isEmpty) {
      return ListView(
        children: [
          const SizedBox(height: 120),
          Center(
            child: Text(routesVm.errorMessage ?? 'Error cargando rutas'),
          ),
          const SizedBox(height: 8),
          Center(
            child: FilledButton(
              onPressed: routesVm.loadRoutes,
              child: const Text('Reintentar'),
            ),
          ),
        ],
      );
    }

    if (routesVm.routes.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 120),
          Center(child: Text('No hay rutas registradas.')),
        ],
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemBuilder: (context, index) {
        final route = routesVm.routes[index];
        return _RouteCard(
          route: route,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (context) => DeliveryPage(route: route),
              ),
            );
          },
          onEdit: () => _openEditRouteDialog(route),
          onDelete: () => _confirmDeleteRoute(route),
        );
      },
      separatorBuilder: (_, index) => const SizedBox(height: 10),
      itemCount: routesVm.routes.length,
    );
  }
}

class _RouteCard extends StatelessWidget {
  const _RouteCard({
    required this.route,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final RouteEntity route;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        title: Text('${route.code} - ${route.name}'),
        subtitle: Text('Estado: ${route.status}'),
        trailing: Wrap(
          spacing: 2,
          children: [
            IconButton(
              tooltip: 'Editar',
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Eliminar',
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
      ),
    );
  }
}



