import 'dart:async';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/producto_entity.dart';
import '../../domain/entities/producto_input_entity.dart';
import '../../core/config/env.dart';
import '../viewmodels/carrito_viewmodel.dart';
import '../viewmodels/productos_viewmodel.dart';
import '../viewmodels/view_state.dart';

class ProductosPage extends StatefulWidget {
  const ProductosPage({super.key});

  @override
  State<ProductosPage> createState() => _ProductosPageState();
}

class _ProductosPageState extends State<ProductosPage> {
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductosViewModel>().loadProductos();
    });
  }

  Future<String?> _pickImage() async {
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    return image?.path;
  }

  Widget _buildSearchBar(BuildContext context) {
    final vm = context.read<ProductosViewModel>();
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onChanged: (value) {
              _debounce?.cancel();
              _debounce = Timer(const Duration(milliseconds: 400), () {
                vm.loadProductos(query: value);
              });
            },
            onSubmitted: (value) => vm.loadProductos(query: value),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: 'Buscar productos',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        FilledButton(
          onPressed: () => vm.loadProductos(query: _searchController.text),
          child: const Text('Buscar'),
        ),
      ],
    );
  }

  String _resolveImageUrl(String raw) {
    final value = raw.trim();
    if (value.isEmpty) {
      return '';
    }
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }
    if (value.startsWith('/')) {
      return '${Env.baseUrl}$value';
    }
    return '${Env.baseUrl}/$value';
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _openCreateDialog() async {
    final vm = context.read<ProductosViewModel>();

    final nombreCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final precioCtrl = TextEditingController();
    final stockCtrl = TextEditingController();

    String? fotoPath;
    String? error;
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('Nuevo producto'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nombreCtrl,
                      decoration: const InputDecoration(labelText: 'Nombre'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: descCtrl,
                      decoration: const InputDecoration(labelText: 'Descripcion'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: precioCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Precio'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: stockCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Stock'),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            fotoPath == null
                                ? 'Sin foto'
                                : 'Foto seleccionada',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () async {
                            final path = await _pickImage();
                            if (path == null) {
                              return;
                            }
                            setStateDialog(() {
                              fotoPath = path;
                            });
                          },
                          icon: const Icon(Icons.photo_library_outlined),
                          label: const Text('Foto'),
                        ),
                      ],
                    ),
                    if (error != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        error!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: saving ? null : () => Navigator.pop(dialogContext),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: saving
                      ? null
                      : () async {
                          final nombre = nombreCtrl.text.trim();
                          final descripcion = descCtrl.text.trim();
                          final precio = double.tryParse(precioCtrl.text.trim());
                          final stock = int.tryParse(stockCtrl.text.trim());

                          if (nombre.isEmpty || precio == null || stock == null) {
                            setStateDialog(() {
                              error = 'Completa nombre, precio y stock.';
                            });
                            return;
                          }

                          setStateDialog(() {
                            saving = true;
                            error = null;
                          });

                          final success = await vm.createProducto(
                            ProductoInputEntity(
                              nombre: nombre,
                              descripcion: descripcion.isEmpty
                                  ? null
                                  : descripcion,
                              precio: precio,
                              stock: stock,
                              fotoPath: fotoPath,
                            ),
                          );

                          if (!mounted) {
                            return;
                          }

                          if (success) {
                            Navigator.pop(dialogContext);
                            _showMessage('Producto creado.');
                          } else {
                            setStateDialog(() {
                              saving = false;
                              error = vm.errorMessage ??
                                  'No se pudo crear el producto.';
                            });
                          }
                        },
                  child: saving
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
  }

  Future<void> _openEditDialog(ProductoEntity producto) async {
    final vm = context.read<ProductosViewModel>();

    final nombreCtrl = TextEditingController(text: producto.nombre);
    final descCtrl = TextEditingController(text: producto.descripcion ?? '');
    final precioCtrl = TextEditingController(text: producto.precio.toString());
    final stockCtrl = TextEditingController(text: producto.stock.toString());

    String? error;
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('Editar producto'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nombreCtrl,
                      decoration: const InputDecoration(labelText: 'Nombre'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: descCtrl,
                      decoration: const InputDecoration(labelText: 'Descripcion'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: precioCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Precio'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: stockCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Stock'),
                    ),
                    if (error != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        error!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: saving ? null : () => Navigator.pop(dialogContext),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: saving
                      ? null
                      : () async {
                          final nombre = nombreCtrl.text.trim();
                          final descripcion = descCtrl.text.trim();
                          final precio = double.tryParse(precioCtrl.text.trim());
                          final stock = int.tryParse(stockCtrl.text.trim());

                          if (nombre.isEmpty || precio == null || stock == null) {
                            setStateDialog(() {
                              error = 'Completa nombre, precio y stock.';
                            });
                            return;
                          }

                          setStateDialog(() {
                            saving = true;
                            error = null;
                          });

                          final success = await vm.updateProducto(
                            id: producto.id,
                            data: {
                              'nombre': nombre,
                              'descripcion': descripcion,
                              'precio': precio,
                              'stock': stock,
                            },
                          );

                          if (!mounted) {
                            return;
                          }

                          if (success) {
                            Navigator.pop(dialogContext);
                            _showMessage('Producto actualizado.');
                          } else {
                            setStateDialog(() {
                              saving = false;
                              error = vm.errorMessage ??
                                  'No se pudo actualizar.';
                            });
                          }
                        },
                  child: saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Actualizar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProductosViewModel>();
    final cartVm = context.watch<CarritoViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Productos'),
        actions: [
          IconButton(
            tooltip: 'Refrescar',
            onPressed: vm.loadProductos,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Nuevo producto',
            onPressed: _openCreateDialog,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: _buildSearchBar(context),
          ),
          if (vm.status == ViewStatus.loading && vm.productos.isNotEmpty)
            const LinearProgressIndicator(minHeight: 2),
          Expanded(child: _buildBody(vm, cartVm)),
        ],
      ),
    );
  }

  void _openProductoDetalle(
    ProductoEntity producto,
    CarritoViewModel cartVm,
  ) {
    final rawImage = (producto.foto ?? '').trim();
    final imageUrl = _resolveImageUrl(rawImage);
    final hasImage = imageUrl.isNotEmpty;
    final price = producto.precio.toStringAsFixed(2);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          initialChildSize: 0.55,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          builder: (context, scrollController) {
            return Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                controller: scrollController,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 44,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE2E8F0),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    if (hasImage)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.network(
                          imageUrl,
                          height: 180,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            height: 180,
                            color: const Color(0xFFF1F5F9),
                            child: const Center(
                              child: Icon(Icons.broken_image_outlined),
                            ),
                          ),
                        ),
                      )
                    else
                      Container(
                        height: 180,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Center(
                          child: Icon(Icons.fastfood, color: Color(0xFF94A3B8)),
                        ),
                      ),
                    const SizedBox(height: 12),
                    Text(
                      producto.nombre,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      (producto.descripcion ?? '').trim().isEmpty
                          ? 'Sin descripcion.'
                          : producto.descripcion!,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: const Color(0xFF475569),
                          ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text('USD $price'),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE2F2FF),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text('Stock ${producto.stock}'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () async {
                          final success = await cartVm.agregar(
                            productoId: producto.id,
                            cantidad: 1,
                          );
                          if (success) {
                            if (mounted) {
                              Navigator.pop(sheetContext);
                              _showMessage('Agregado al carrito');
                            }
                          } else {
                            if (mounted) {
                              _showMessage(
                                cartVm.errorMessage ??
                                    'No se pudo agregar al carrito',
                              );
                            }
                          }
                        },
                        icon: const Icon(Icons.add_shopping_cart_outlined),
                        label: const Text('Agregar al carrito'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildBody(ProductosViewModel vm, CarritoViewModel cartVm) {
    if (vm.status == ViewStatus.loading && vm.productos.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (vm.status == ViewStatus.error && vm.productos.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(vm.errorMessage ?? 'Error al cargar productos'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: vm.loadProductos,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    if (vm.productos.isEmpty) {
      return const Center(child: Text('No hay productos registrados.'));
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: vm.productos.length + 1,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        if (index == vm.productos.length) {
          if (!vm.hasMore) {
            return const SizedBox(height: 60);
          }
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child: vm.loadingMore
                  ? const CircularProgressIndicator()
                  : OutlinedButton(
                      onPressed: vm.loadMore,
                      child: const Text('Cargar mas'),
                    ),
            ),
          );
        }
        final producto = vm.productos[index];
        final rawImage = (producto.foto ?? '').trim();
        final imageUrl = _resolveImageUrl(rawImage);
        final hasImage = imageUrl.isNotEmpty;
        final price = producto.precio.toStringAsFixed(2);

        return Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _openProductoDetalle(producto, cartVm),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(16),
                          image: hasImage
                              ? DecorationImage(
                                  image: NetworkImage(imageUrl),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: !hasImage
                            ? const Icon(
                                Icons.fastfood,
                                color: Color(0xFF94A3B8),
                              )
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              producto.nombre,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              producto.descripcion ?? '',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: const Color(0xFF64748B)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text('USD $price'),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE2F2FF),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text('Stock ${producto.stock}'),
                      ),
                      const Spacer(),
                      FilledButton.icon(
                        onPressed: () async {
                          final success = await cartVm.agregar(
                            productoId: producto.id,
                            cantidad: 1,
                          );
                          if (success) {
                            _showMessage('Agregado al carrito');
                          } else {
                            _showMessage(
                              cartVm.errorMessage ??
                                  'No se pudo agregar al carrito',
                            );
                          }
                        },
                        icon: const Icon(Icons.add_shopping_cart_outlined),
                        label: const Text('Agregar'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
