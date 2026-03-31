import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/location/location_service.dart';
import 'core/network/api_client.dart';
import 'core/network/tracking_socket_service.dart';
import 'core/storage/token_storage.dart';
import 'core/storage/tracking_queue_storage.dart';
import 'data/datasources/auth_remote_ds.dart';
import 'data/datasources/deliveries_remote_ds.dart';
import 'data/datasources/routes_remote_ds.dart';
import 'data/datasources/tracking_remote_ds.dart';
import 'data/datasources/empresas_remote_ds.dart';
import 'data/datasources/usuarios_remote_ds.dart';
import 'data/datasources/pedidos_remote_ds.dart';
import 'data/datasources/productos_remote_ds.dart';
import 'data/datasources/carrito_remote_ds.dart';
import 'data/datasources/payments_remote_ds.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/deliveries_repository_impl.dart';
import 'data/repositories/routes_repository_impl.dart';
import 'data/repositories/tracking_repository_impl.dart';
import 'data/repositories/empresas_repository_impl.dart';
import 'data/repositories/usuarios_repository_impl.dart';
import 'data/repositories/pedidos_repository_impl.dart';
import 'data/repositories/productos_repository_impl.dart';
import 'data/repositories/carrito_repository_impl.dart';
import 'data/repositories/payments_repository_impl.dart';
import 'domain/usecases/get_routes_usecase.dart';
import 'domain/usecases/login_usecase.dart';
import 'domain/usecases/register_usecase.dart';
import 'domain/usecases/get_empresa_me_usecase.dart';
import 'domain/usecases/list_usuarios_usecase.dart';
import 'domain/usecases/create_usuario_usecase.dart';
import 'domain/usecases/update_usuario_me_usecase.dart';
import 'domain/usecases/update_usuario_usecase.dart';
import 'domain/usecases/delete_usuario_usecase.dart';
import 'domain/usecases/list_pedidos_usecase.dart';
import 'domain/usecases/create_pedido_usecase.dart';
import 'domain/usecases/update_pedido_usecase.dart';
import 'domain/usecases/delete_pedido_usecase.dart';
import 'domain/usecases/quote_pedido_usecase.dart';
import 'domain/usecases/list_productos_usecase.dart';
import 'domain/usecases/create_producto_usecase.dart';
import 'domain/usecases/update_producto_usecase.dart';
import 'domain/usecases/get_carrito_usecase.dart';
import 'domain/usecases/agregar_carrito_usecase.dart';
import 'domain/usecases/quitar_carrito_usecase.dart';
import 'domain/usecases/vaciar_carrito_usecase.dart';
import 'domain/usecases/create_transfer_payment_usecase.dart';
import 'domain/usecases/create_cash_payment_usecase.dart';
import 'domain/usecases/get_payment_usecase.dart';
import 'domain/usecases/confirm_payment_usecase.dart';
import 'presentation/viewmodels/auth_viewmodel.dart';
import 'presentation/viewmodels/deliveries_viewmodel.dart';
import 'presentation/viewmodels/routes_viewmodel.dart';
import 'presentation/viewmodels/tracking_viewmodel.dart';
import 'presentation/viewmodels/empresa_viewmodel.dart';
import 'presentation/viewmodels/usuarios_viewmodel.dart';
import 'presentation/viewmodels/pedidos_viewmodel.dart';
import 'presentation/viewmodels/productos_viewmodel.dart';
import 'presentation/viewmodels/carrito_viewmodel.dart';
import 'presentation/viewmodels/payments_viewmodel.dart';
import 'presentation/viewmodels/nav_viewmodel.dart';
import 'presentation/viewmodels/orders_viewmodel.dart';
import 'presentation/views/login_page.dart';
import 'presentation/views/delivery_showcase_page.dart';
import 'presentation/views/ecommerce_shell_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final dependencies = AppDependencies.build();
  await dependencies.authViewModel.restoreSession();

  runApp(PymesApp(dependencies: dependencies));
}

class AppDependencies {
  AppDependencies({
    required this.authViewModel,
    required this.routesViewModel,
    required this.deliveriesViewModel,
    required this.trackingViewModel,
    required this.empresaViewModel,
    required this.usuariosViewModel,
    required this.pedidosViewModel,
    required this.productosViewModel,
    required this.carritoViewModel,
    required this.paymentsViewModel,
    required this.ordersViewModel,
    required this.navViewModel,
  });

  final AuthViewModel authViewModel;
  final RoutesViewModel routesViewModel;
  final DeliveriesViewModel deliveriesViewModel;
  final TrackingViewModel trackingViewModel;
  final EmpresaViewModel empresaViewModel;
  final UsuariosViewModel usuariosViewModel;
  final PedidosViewModel pedidosViewModel;
  final ProductosViewModel productosViewModel;
  final CarritoViewModel carritoViewModel;
  final PaymentsViewModel paymentsViewModel;
  final OrdersViewModel ordersViewModel;
  final NavViewModel navViewModel;

  factory AppDependencies.build() {
    final tokenStorage = TokenStorage();
    final trackingQueueStorage = TrackingQueueStorage();
    final locationService = LocationService();
    final socketService = TrackingSocketService();
    final apiClient = ApiClient(tokenStorage: tokenStorage);

    final authRemoteDs = AuthRemoteDataSource(apiClient.dio);
    final routesRemoteDs = RoutesRemoteDataSource(apiClient.dio);
    final deliveriesRemoteDs = DeliveriesRemoteDataSource(apiClient.dio);
    final trackingRemoteDs = TrackingRemoteDataSource(apiClient.dio);

    final empresasRemoteDs = EmpresasRemoteDataSource(apiClient.dio);
    final usuariosRemoteDs = UsuariosRemoteDataSource(apiClient.dio);
    final pedidosRemoteDs = PedidosRemoteDataSource(apiClient.dio);
    final productosRemoteDs = ProductosRemoteDataSource(apiClient.dio);
    final carritoRemoteDs = CarritoRemoteDataSource(apiClient.dio);
    final paymentsRemoteDs = PaymentsRemoteDataSource(apiClient.dio);

    final authRepository = AuthRepositoryImpl(
      remoteDataSource: authRemoteDs,
      tokenStorage: tokenStorage,
    );

    final routesRepository = RoutesRepositoryImpl(routesRemoteDs);
    final deliveriesRepository = DeliveriesRepositoryImpl(deliveriesRemoteDs);
    final trackingRepository = TrackingRepositoryImpl(trackingRemoteDs);

    final empresasRepository = EmpresasRepositoryImpl(empresasRemoteDs);
    final usuariosRepository = UsuariosRepositoryImpl(usuariosRemoteDs);
    final pedidosRepository = PedidosRepositoryImpl(pedidosRemoteDs);
    final productosRepository = ProductosRepositoryImpl(productosRemoteDs);
    final carritoRepository = CarritoRepositoryImpl(carritoRemoteDs);
    final paymentsRepository = PaymentsRepositoryImpl(paymentsRemoteDs);

    final getEmpresaMeUseCase = GetEmpresaMeUseCase(empresasRepository);
    final listUsuariosUseCase = ListUsuariosUseCase(usuariosRepository);
    final createUsuarioUseCase = CreateUsuarioUseCase(usuariosRepository);
    final updateUsuarioMeUseCase = UpdateUsuarioMeUseCase(usuariosRepository);
    final updateUsuarioUseCase = UpdateUsuarioUseCase(usuariosRepository);
    final deleteUsuarioUseCase = DeleteUsuarioUseCase(usuariosRepository);
    final listPedidosUseCase = ListPedidosUseCase(pedidosRepository);
    final createPedidoUseCase = CreatePedidoUseCase(pedidosRepository);
    final updatePedidoUseCase = UpdatePedidoUseCase(pedidosRepository);
    final deletePedidoUseCase = DeletePedidoUseCase(pedidosRepository);
    final quotePedidoUseCase = QuotePedidoUseCase(pedidosRepository);
    final listProductosUseCase = ListProductosUseCase(productosRepository);
    final createProductoUseCase = CreateProductoUseCase(productosRepository);
    final updateProductoUseCase = UpdateProductoUseCase(productosRepository);
    final getCarritoUseCase = GetCarritoUseCase(carritoRepository);
    final agregarCarritoUseCase = AgregarCarritoUseCase(carritoRepository);
    final quitarCarritoUseCase = QuitarCarritoUseCase(carritoRepository);
    final vaciarCarritoUseCase = VaciarCarritoUseCase(carritoRepository);
    final createTransferPaymentUseCase =
        CreateTransferPaymentUseCase(paymentsRepository);
    final createCashPaymentUseCase =
        CreateCashPaymentUseCase(paymentsRepository);
    final getPaymentUseCase = GetPaymentUseCase(paymentsRepository);
    final confirmPaymentUseCase = ConfirmPaymentUseCase(paymentsRepository);

    return AppDependencies(
      authViewModel: AuthViewModel(
        loginUseCase: LoginUseCase(authRepository),
        registerUseCase: RegisterUseCase(authRepository),
        updateUsuarioMeUseCase: updateUsuarioMeUseCase,
        authRepository: authRepository,
      ),
      routesViewModel: RoutesViewModel(
        getRoutesUseCase: GetRoutesUseCase(routesRepository),
        routesRepository: routesRepository,
      ),
      deliveriesViewModel: DeliveriesViewModel(
        deliveriesRepository: deliveriesRepository,
      ),
      trackingViewModel: TrackingViewModel(
        trackingRepository: trackingRepository,
        queueStorage: trackingQueueStorage,
        locationService: locationService,
        socketService: socketService,
        tokenStorage: tokenStorage,
      ),
      empresaViewModel: EmpresaViewModel(
        getEmpresaMeUseCase: getEmpresaMeUseCase,
      ),
      usuariosViewModel: UsuariosViewModel(
        listUsuariosUseCase: listUsuariosUseCase,
        createUsuarioUseCase: createUsuarioUseCase,
        updateUsuarioUseCase: updateUsuarioUseCase,
        deleteUsuarioUseCase: deleteUsuarioUseCase,
      ),
      pedidosViewModel: PedidosViewModel(
        listPedidosUseCase: listPedidosUseCase,
        createPedidoUseCase: createPedidoUseCase,
        updatePedidoUseCase: updatePedidoUseCase,
        deletePedidoUseCase: deletePedidoUseCase,
        quotePedidoUseCase: quotePedidoUseCase,
      ),
      productosViewModel: ProductosViewModel(
        listProductosUseCase: listProductosUseCase,
        createProductoUseCase: createProductoUseCase,
        updateProductoUseCase: updateProductoUseCase,
      ),
      carritoViewModel: CarritoViewModel(
        getCarritoUseCase: getCarritoUseCase,
        agregarCarritoUseCase: agregarCarritoUseCase,
        quitarCarritoUseCase: quitarCarritoUseCase,
        vaciarCarritoUseCase: vaciarCarritoUseCase,
      ),
      paymentsViewModel: PaymentsViewModel(
        createTransferPaymentUseCase: createTransferPaymentUseCase,
        createCashPaymentUseCase: createCashPaymentUseCase,
        getPaymentUseCase: getPaymentUseCase,
        confirmPaymentUseCase: confirmPaymentUseCase,
      ),
      ordersViewModel: OrdersViewModel(createPedidoUseCase, deletePedidoUseCase),
      navViewModel: NavViewModel(),
    );
  }
}

class PymesApp extends StatelessWidget {
  const PymesApp({
    super.key,
    required this.dependencies,
  });

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    const baseColorScheme = ColorScheme.light(
      primary: Color(0xFF0F766E),
      secondary: Color(0xFF2563EB),
      surface: Color(0xFFFFFFFF),
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: Color(0xFF0F172A),
      error: Color(0xFFBE123C),
      onError: Colors.white,
    );

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthViewModel>.value(
          value: dependencies.authViewModel,
        ),
        ChangeNotifierProvider<RoutesViewModel>.value(
          value: dependencies.routesViewModel,
        ),
        ChangeNotifierProvider<DeliveriesViewModel>.value(
          value: dependencies.deliveriesViewModel,
        ),
        ChangeNotifierProvider<TrackingViewModel>.value(
          value: dependencies.trackingViewModel,
        ),
        ChangeNotifierProvider<EmpresaViewModel>.value(
          value: dependencies.empresaViewModel,
        ),
        ChangeNotifierProvider<UsuariosViewModel>.value(
          value: dependencies.usuariosViewModel,
        ),
        ChangeNotifierProvider<PedidosViewModel>.value(
          value: dependencies.pedidosViewModel,
        ),
        ChangeNotifierProvider<ProductosViewModel>.value(
          value: dependencies.productosViewModel,
        ),
        ChangeNotifierProvider<CarritoViewModel>.value(
          value: dependencies.carritoViewModel,
        ),
        ChangeNotifierProvider<PaymentsViewModel>.value(
          value: dependencies.paymentsViewModel,
        ),
        ChangeNotifierProvider<OrdersViewModel>.value(
          value: dependencies.ordersViewModel,
        ),
        ChangeNotifierProvider<NavViewModel>.value(
          value: dependencies.navViewModel,
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'PYMES Delivery',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: baseColorScheme,
          scaffoldBackgroundColor: const Color(0xFFF4F8FB),
          textTheme: ThemeData.light().textTheme.copyWith(
                headlineSmall: const TextStyle(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
                titleMedium: const TextStyle(fontWeight: FontWeight.w600),
                bodyMedium: const TextStyle(
                  fontSize: 14,
                  height: 1.35,
                ),
              ),
          cardTheme: CardThemeData(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            color: Colors.white,
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            isDense: true,
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
        home: Consumer<AuthViewModel>(
          builder: (context, authViewModel, _) {
            if (authViewModel.isCheckingSession) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            if (authViewModel.isAuthenticated) {
              return const EcommerceShellPage();
            }

            return const LoginPage();
          },
        ),
      ),
    );
  }
}








