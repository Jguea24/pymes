
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/pedido_entity.dart';
import '../../domain/entities/pedido_input_entity.dart';
import '../../domain/entities/usuario_entity.dart';
import '../viewmodels/empresa_viewmodel.dart';
import '../viewmodels/pedidos_viewmodel.dart';
import '../viewmodels/usuarios_viewmodel.dart';
import '../viewmodels/view_state.dart';

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Administracion'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Empresa'),
              Tab(text: 'Usuarios'),
              Tab(text: 'Pedidos'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _EmpresaTab(),
            _UsuariosTab(),
            _PedidosTab(),
          ],
        ),
      ),
    );
  }
}

class _EmpresaTab extends StatefulWidget {
  const _EmpresaTab();

  @override
  State<_EmpresaTab> createState() => _EmpresaTabState();
}

class _EmpresaTabState extends State<_EmpresaTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<EmpresaViewModel>();
      if (vm.status == ViewStatus.idle && vm.empresa == null) {
        vm.loadEmpresa();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EmpresaViewModel>();
    final empresa = vm.empresa;

    if (vm.status == ViewStatus.loading && empresa == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (vm.status == ViewStatus.error && empresa == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(vm.errorMessage ?? 'No se pudo cargar la empresa.'),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: vm.loadEmpresa,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    if (empresa == null) {
      return const Center(child: Text('Sin informacion de empresa.'));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  empresa.nombre,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 12),
                _InfoRow(label: 'Plan', value: empresa.plan ?? '-'),
                _InfoRow(label: 'Email', value: empresa.email ?? '-'),
                _InfoRow(label: 'Telefono', value: empresa.telefono ?? '-'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _UsuariosTab extends StatefulWidget {
  const _UsuariosTab();

  @override
  State<_UsuariosTab> createState() => _UsuariosTabState();
}

class _UsuariosTabState extends State<_UsuariosTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<UsuariosViewModel>();
      if (vm.status == ViewStatus.idle && vm.usuarios.isEmpty) {
        vm.loadUsuarios();
      }
    });
  }

  Future<void> _openCreateUserDialog(BuildContext context) async {
    final vm = context.read<UsuariosViewModel>();
    final emailController = TextEditingController();
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final passwordController = TextEditingController();
    final roleController = TextEditingController();

    bool isSaving = false;
    String? dialogError;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('Nuevo usuario'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: emailController,
                      decoration: const InputDecoration(labelText: 'Email'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Nombre'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: phoneController,
                      decoration: const InputDecoration(labelText: 'Telefono'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: passwordController,
                      decoration: const InputDecoration(labelText: 'Contrasena'),
                      obscureText: true,
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: roleController,
                      decoration: const InputDecoration(
                        labelText: 'Rol (opcional)',
                        hintText: 'ADMIN o REPARTIDOR',
                      ),
                    ),
                    if (dialogError != null) ...[
                      const SizedBox(height: 10),
                      Text(dialogError!, style: const TextStyle(color: Colors.red)),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving ? null : () => Navigator.pop(dialogContext),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          final email = emailController.text.trim();
                          final nombre = nameController.text.trim();
                          final telefono = phoneController.text.trim();
                          final password = passwordController.text.trim();
                          final role = roleController.text.trim();

                          if (email.isEmpty || nombre.isEmpty || password.isEmpty) {
                            setStateDialog(() {
                              dialogError = 'Email, nombre y contrasena son obligatorios.';
                            });
                            return;
                          }

                          setStateDialog(() {
                            isSaving = true;
                            dialogError = null;
                          });

                          final success = await vm.createUsuario(
                            email: email,
                            nombre: nombre,
                            telefono: telefono,
                            password: password,
                            role: role.isEmpty ? null : role,
                          );

                          if (!mounted) {
                            return;
                          }

                          if (success) {
                            Navigator.pop(dialogContext);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Usuario creado.')),
                            );
                          } else {
                            setStateDialog(() {
                              isSaving = false;
                              dialogError = vm.errorMessage ?? 'No se pudo crear el usuario.';
                            });
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Guardar'),
                ),
              ],
            );
          },
        );
      },
    );

    emailController.dispose();
    nameController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    roleController.dispose();
  }
  Future<void> _openEditUserDialog(BuildContext context, UsuarioEntity user) async {
    final vm = context.read<UsuariosViewModel>();
    final emailController = TextEditingController(text: user.email);
    final nameController = TextEditingController(text: user.nombre ?? '');
    final phoneController = TextEditingController(text: user.telefono ?? '');
    final passwordController = TextEditingController();
    final roleController = TextEditingController(text: user.role ?? '');

    bool isSaving = false;
    String? dialogError;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('Editar usuario'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: emailController,
                      decoration: const InputDecoration(labelText: 'Email'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Nombre'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: phoneController,
                      decoration: const InputDecoration(labelText: 'Telefono'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: passwordController,
                      decoration: const InputDecoration(
                        labelText: 'Nueva contrasena (opcional)',
                      ),
                      obscureText: true,
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: roleController,
                      decoration: const InputDecoration(
                        labelText: 'Rol (opcional)',
                        hintText: 'ADMIN o REPARTIDOR',
                      ),
                    ),
                    if (dialogError != null) ...[
                      const SizedBox(height: 10),
                      Text(dialogError!, style: const TextStyle(color: Colors.red)),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving ? null : () => Navigator.pop(dialogContext),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          final email = emailController.text.trim();
                          final nombre = nameController.text.trim();
                          final telefono = phoneController.text.trim();
                          final password = passwordController.text.trim();
                          final role = roleController.text.trim();

                          if (email.isEmpty || nombre.isEmpty) {
                            setStateDialog(() {
                              dialogError = 'Email y nombre son obligatorios.';
                            });
                            return;
                          }

                          setStateDialog(() {
                            isSaving = true;
                            dialogError = null;
                          });

                          final success = await vm.updateUsuario(
                            id: user.id,
                            email: email,
                            nombre: nombre,
                            telefono: telefono,
                            password: password.isEmpty ? null : password,
                            role: role.isEmpty ? null : role,
                          );

                          if (!mounted) {
                            return;
                          }

                          if (success) {
                            Navigator.pop(dialogContext);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Usuario actualizado.')),
                            );
                          } else {
                            setStateDialog(() {
                              isSaving = false;
                              dialogError = vm.errorMessage ?? 'No se pudo actualizar el usuario.';
                            });
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Guardar'),
                ),
              ],
            );
          },
        );
      },
    );

    emailController.dispose();
    nameController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    roleController.dispose();
  }

  Future<void> _confirmDeleteUser(BuildContext context, UsuarioEntity user) async {
    final vm = context.read<UsuariosViewModel>();

    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Eliminar usuario'),
          content: Text('Eliminar a ${user.displayName}?'),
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

    final success = await vm.deleteUsuario(user.id);
    if (!mounted) {
      return;
    }

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Usuario eliminado.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(vm.errorMessage ?? 'No se pudo eliminar.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<UsuariosViewModel>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Usuarios registrados',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              FilledButton.icon(
                onPressed: () => _openCreateUserDialog(context),
                icon: const Icon(Icons.person_add_alt_1_outlined, size: 18),
                label: const Text('Nuevo'),
              ),
            ],
          ),
        ),
        if (vm.status == ViewStatus.loading && vm.usuarios.isEmpty)
          const Expanded(child: Center(child: CircularProgressIndicator()))
        else if (vm.status == ViewStatus.error && vm.usuarios.isEmpty)
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(vm.errorMessage ?? 'Error cargando usuarios'),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: vm.loadUsuarios,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
          )
        else
          Expanded(
            child: RefreshIndicator(
              onRefresh: vm.loadUsuarios,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                itemCount: vm.usuarios.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final user = vm.usuarios[index];
                  final role = (user.role ?? '').trim();
                  final roleText = role.isEmpty ? 'Sin rol' : role;

                  return Card(
                    child: ListTile(
                      title: Text(user.displayName),
                      subtitle: Text('${user.email}\n$roleText'),
                      isThreeLine: true,
                      leading: const Icon(Icons.person_outline),
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) async {
                          if (value == 'edit') {
                            await _openEditUserDialog(context, user);
                          }
                          if (value == 'delete') {
                            await _confirmDeleteUser(context, user);
                          }
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(value: 'edit', child: Text('Editar')),
                          PopupMenuItem(value: 'delete', child: Text('Eliminar')),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}

class _PedidosTab extends StatefulWidget {
  const _PedidosTab();

  @override
  State<_PedidosTab> createState() => _PedidosTabState();
}

class _PedidosTabState extends State<_PedidosTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<PedidosViewModel>();
      if (vm.status == ViewStatus.idle && vm.pedidos.isEmpty) {
        vm.loadPedidos();
      }
    });
  }

  Future<void> _openCreatePedidoDialog(BuildContext context) async {
    final vm = context.read<PedidosViewModel>();
    final clienteController = TextEditingController();
    final telefonoController = TextEditingController();
    final direccionController = TextEditingController();
    final latitudController = TextEditingController();
    final longitudController = TextEditingController();
    final estadoController = TextEditingController(text: 'PENDIENTE');
    final ventanaInicioController = TextEditingController();
    final ventanaFinController = TextEditingController();
    final notasController = TextEditingController();

    bool isSaving = false;
    String? dialogError;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('Nuevo pedido'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: clienteController,
                      decoration: const InputDecoration(labelText: 'Cliente'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: telefonoController,
                      decoration: const InputDecoration(labelText: 'Telefono'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: direccionController,
                      decoration: const InputDecoration(labelText: 'Direccion'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: latitudController,
                      decoration: const InputDecoration(labelText: 'Latitud'),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: longitudController,
                      decoration: const InputDecoration(labelText: 'Longitud'),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: estadoController,
                      decoration: const InputDecoration(labelText: 'Estado'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: ventanaInicioController,
                      decoration: const InputDecoration(
                        labelText: 'Ventana inicio (ISO)',
                        hintText: '2026-03-29T08:00:00Z',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: ventanaFinController,
                      decoration: const InputDecoration(
                        labelText: 'Ventana fin (ISO)',
                        hintText: '2026-03-29T12:00:00Z',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: notasController,
                      decoration: const InputDecoration(labelText: 'Notas'),
                      maxLines: 2,
                    ),
                    if (dialogError != null) ...[
                      const SizedBox(height: 10),
                      Text(dialogError!, style: const TextStyle(color: Colors.red)),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving ? null : () => Navigator.pop(dialogContext),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          final cliente = clienteController.text.trim();
                          final telefono = telefonoController.text.trim();
                          final direccion = direccionController.text.trim();
                          final latitud = double.tryParse(latitudController.text.trim());
                          final longitud = double.tryParse(longitudController.text.trim());
                          final estado = estadoController.text.trim();

                          if (cliente.isEmpty || telefono.isEmpty || direccion.isEmpty) {
                            setStateDialog(() {
                              dialogError = 'Cliente, telefono y direccion son obligatorios.';
                            });
                            return;
                          }

                          if (latitud == null || longitud == null) {
                            setStateDialog(() {
                              dialogError = 'Latitud y longitud deben ser numeros.';
                            });
                            return;
                          }

                          if (estado.isEmpty) {
                            setStateDialog(() {
                              dialogError = 'Estado es obligatorio.';
                            });
                            return;
                          }

                          setStateDialog(() {
                            isSaving = true;
                            dialogError = null;
                          });

                          final input = PedidoInputEntity(
                            clienteNombre: cliente,
                            clienteTelefono: telefono,
                            direccion: direccion,
                            latitud: latitud,
                            longitud: longitud,
                            estado: estado,
                            ventanaInicio: ventanaInicioController.text.trim().isEmpty
                                ? null
                                : ventanaInicioController.text.trim(),
                            ventanaFin: ventanaFinController.text.trim().isEmpty
                                ? null
                                : ventanaFinController.text.trim(),
                            notas: notasController.text.trim().isEmpty
                                ? null
                                : notasController.text.trim(),
                          );

                          final success = await vm.createPedido(input);

                          if (!mounted) {
                            return;
                          }

                          if (success) {
                            Navigator.pop(dialogContext);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Pedido creado.')),
                            );
                          } else {
                            setStateDialog(() {
                              isSaving = false;
                              dialogError = vm.errorMessage ?? 'No se pudo crear el pedido.';
                            });
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Guardar'),
                ),
              ],
            );
          },
        );
      },
    );

    clienteController.dispose();
    telefonoController.dispose();
    direccionController.dispose();
    latitudController.dispose();
    longitudController.dispose();
    estadoController.dispose();
    ventanaInicioController.dispose();
    ventanaFinController.dispose();
    notasController.dispose();
  }
  Future<void> _openEditPedidoDialog(BuildContext context, PedidoEntity pedido) async {
    final vm = context.read<PedidosViewModel>();
    final clienteController = TextEditingController(text: pedido.clienteNombre);
    final telefonoController = TextEditingController(text: pedido.clienteTelefono);
    final direccionController = TextEditingController(text: pedido.direccion);
    final latitudController = TextEditingController(text: pedido.latitud.toString());
    final longitudController = TextEditingController(text: pedido.longitud.toString());
    final estadoController = TextEditingController(text: pedido.estado);
    final ventanaInicioController = TextEditingController(text: pedido.ventanaInicio ?? '');
    final ventanaFinController = TextEditingController(text: pedido.ventanaFin ?? '');
    final notasController = TextEditingController(text: pedido.notas ?? '');

    bool isSaving = false;
    String? dialogError;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('Editar pedido'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: clienteController,
                      decoration: const InputDecoration(labelText: 'Cliente'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: telefonoController,
                      decoration: const InputDecoration(labelText: 'Telefono'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: direccionController,
                      decoration: const InputDecoration(labelText: 'Direccion'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: latitudController,
                      decoration: const InputDecoration(labelText: 'Latitud'),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: longitudController,
                      decoration: const InputDecoration(labelText: 'Longitud'),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: estadoController,
                      decoration: const InputDecoration(labelText: 'Estado'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: ventanaInicioController,
                      decoration: const InputDecoration(
                        labelText: 'Ventana inicio (ISO)',
                        hintText: '2026-03-29T08:00:00Z',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: ventanaFinController,
                      decoration: const InputDecoration(
                        labelText: 'Ventana fin (ISO)',
                        hintText: '2026-03-29T12:00:00Z',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: notasController,
                      decoration: const InputDecoration(labelText: 'Notas'),
                      maxLines: 2,
                    ),
                    if (dialogError != null) ...[
                      const SizedBox(height: 10),
                      Text(dialogError!, style: const TextStyle(color: Colors.red)),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving ? null : () => Navigator.pop(dialogContext),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          final cliente = clienteController.text.trim();
                          final telefono = telefonoController.text.trim();
                          final direccion = direccionController.text.trim();
                          final latitud = double.tryParse(latitudController.text.trim());
                          final longitud = double.tryParse(longitudController.text.trim());
                          final estado = estadoController.text.trim();

                          if (cliente.isEmpty || telefono.isEmpty || direccion.isEmpty) {
                            setStateDialog(() {
                              dialogError = 'Cliente, telefono y direccion son obligatorios.';
                            });
                            return;
                          }

                          if (latitud == null || longitud == null) {
                            setStateDialog(() {
                              dialogError = 'Latitud y longitud deben ser numeros.';
                            });
                            return;
                          }

                          if (estado.isEmpty) {
                            setStateDialog(() {
                              dialogError = 'Estado es obligatorio.';
                            });
                            return;
                          }

                          setStateDialog(() {
                            isSaving = true;
                            dialogError = null;
                          });

                          final input = PedidoInputEntity(
                            clienteNombre: cliente,
                            clienteTelefono: telefono,
                            direccion: direccion,
                            latitud: latitud,
                            longitud: longitud,
                            estado: estado,
                            ventanaInicio: ventanaInicioController.text.trim().isEmpty
                                ? null
                                : ventanaInicioController.text.trim(),
                            ventanaFin: ventanaFinController.text.trim().isEmpty
                                ? null
                                : ventanaFinController.text.trim(),
                            notas: notasController.text.trim().isEmpty
                                ? null
                                : notasController.text.trim(),
                          );

                          final success = await vm.updatePedido(
                            id: pedido.id,
                            input: input,
                          );

                          if (!mounted) {
                            return;
                          }

                          if (success) {
                            Navigator.pop(dialogContext);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Pedido actualizado.')),
                            );
                          } else {
                            setStateDialog(() {
                              isSaving = false;
                              dialogError = vm.errorMessage ?? 'No se pudo actualizar el pedido.';
                            });
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Guardar'),
                ),
              ],
            );
          },
        );
      },
    );

    clienteController.dispose();
    telefonoController.dispose();
    direccionController.dispose();
    latitudController.dispose();
    longitudController.dispose();
    estadoController.dispose();
    ventanaInicioController.dispose();
    ventanaFinController.dispose();
    notasController.dispose();
  }

  Future<void> _confirmDeletePedido(BuildContext context, PedidoEntity pedido) async {
    final vm = context.read<PedidosViewModel>();

    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Eliminar pedido'),
          content: Text('Eliminar el pedido de ${pedido.clienteNombre}?'),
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

    final success = await vm.deletePedido(pedido.id);
    if (!mounted) {
      return;
    }

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pedido eliminado.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(vm.errorMessage ?? 'No se pudo eliminar.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PedidosViewModel>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Pedidos',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              FilledButton.icon(
                onPressed: () => _openCreatePedidoDialog(context),
                icon: const Icon(Icons.add_task_outlined, size: 18),
                label: const Text('Nuevo'),
              ),
            ],
          ),
        ),
        if (vm.status == ViewStatus.loading && vm.pedidos.isEmpty)
          const Expanded(child: Center(child: CircularProgressIndicator()))
        else if (vm.status == ViewStatus.error && vm.pedidos.isEmpty)
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(vm.errorMessage ?? 'Error cargando pedidos'),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: vm.loadPedidos,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
          )
        else
          Expanded(
            child: RefreshIndicator(
              onRefresh: vm.loadPedidos,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                itemCount: vm.pedidos.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final pedido = vm.pedidos[index];

                  return Card(
                    child: ListTile(
                      title: Text('${pedido.clienteNombre} · ${pedido.estado}'),
                      subtitle: Text(
                        '${pedido.direccion}\n${pedido.clienteTelefono}',
                      ),
                      isThreeLine: true,
                      leading: const Icon(Icons.local_shipping_outlined),
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) async {
                          if (value == 'edit') {
                            await _openEditPedidoDialog(context, pedido);
                          }
                          if (value == 'delete') {
                            await _confirmDeletePedido(context, pedido);
                          }
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(value: 'edit', child: Text('Editar')),
                          PopupMenuItem(value: 'delete', child: Text('Eliminar')),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
