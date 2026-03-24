import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/network/api_client.dart';
import 'core/storage/token_storage.dart';
import 'data/datasources/auth_remote_ds.dart';
import 'data/datasources/deliveries_remote_ds.dart';
import 'data/datasources/routes_remote_ds.dart';
import 'data/datasources/tracking_remote_ds.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/deliveries_repository_impl.dart';
import 'data/repositories/routes_repository_impl.dart';
import 'data/repositories/tracking_repository_impl.dart';
import 'domain/usecases/get_routes_usecase.dart';
import 'domain/usecases/login_usecase.dart';
import 'domain/usecases/register_usecase.dart';
import 'presentation/viewmodels/auth_viewmodel.dart';
import 'presentation/viewmodels/deliveries_viewmodel.dart';
import 'presentation/viewmodels/routes_viewmodel.dart';
import 'presentation/viewmodels/tracking_viewmodel.dart';
import 'presentation/views/login_page.dart';
import 'presentation/views/routes_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final dependencies = AppDependencies.build();
  dependencies.authViewModel.restoreSession();

  runApp(PymesApp(dependencies: dependencies));
}

class AppDependencies {
  AppDependencies({
    required this.authViewModel,
    required this.routesViewModel,
    required this.deliveriesViewModel,
    required this.trackingViewModel,
  });

  final AuthViewModel authViewModel;
  final RoutesViewModel routesViewModel;
  final DeliveriesViewModel deliveriesViewModel;
  final TrackingViewModel trackingViewModel;

  factory AppDependencies.build() {
    final tokenStorage = TokenStorage();
    final apiClient = ApiClient(tokenStorage: tokenStorage);

    final authRemoteDs = AuthRemoteDataSource(apiClient.dio);
    final routesRemoteDs = RoutesRemoteDataSource(apiClient.dio);
    final deliveriesRemoteDs = DeliveriesRemoteDataSource(apiClient.dio);
    final trackingRemoteDs = TrackingRemoteDataSource(apiClient.dio);

    final authRepository = AuthRepositoryImpl(
      remoteDataSource: authRemoteDs,
      tokenStorage: tokenStorage,
    );

    final routesRepository = RoutesRepositoryImpl(routesRemoteDs);
    final deliveriesRepository = DeliveriesRepositoryImpl(deliveriesRemoteDs);
    final trackingRepository = TrackingRepositoryImpl(trackingRemoteDs);

    return AppDependencies(
      authViewModel: AuthViewModel(
        loginUseCase: LoginUseCase(authRepository),
        registerUseCase: RegisterUseCase(authRepository),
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
      ),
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
              return const RoutesPage();
            }

            return const LoginPage();
          },
        ),
      ),
    );
  }
}

