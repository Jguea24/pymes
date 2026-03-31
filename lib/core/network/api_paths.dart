class ApiPaths {
  ApiPaths._();

  static const authRegister = '/api/auth/register/';
  static const authLogin = '/api/auth/login/';
  static const authRefresh = '/api/auth/refresh/';

  static const empresasMe = '/api/empresas/me/';

  static const usuarios = '/api/usuarios/';
  static String usuarioById(String id) => '/api/usuarios/$id/';
  static const usuariosMe = '/api/usuarios/me/';

  static const pedidos = '/api/pedidos/';
  static const pedidosQuote = '/api/pedidos/quote/';
  static String pedidoById(String id) => '/api/pedidos/$id/';

  static const productos = '/api/productos/';
  static String productoById(String id) => '/api/productos/$id/';

  static const carrito = '/api/carrito/';
  static const carritoAgregar = '/api/carrito/agregar/';
  static const carritoQuitar = '/api/carrito/quitar/';
  static const carritoVaciar = '/api/carrito/vaciar/';

  static const paymentsTransfer = '/api/payments/transfer/';
  static const paymentsCash = '/api/payments/cash/';
  static String paymentById(String id) => '/api/payments/$id/';
  static String paymentConfirm(String id) => '/api/payments/$id/confirm/';

  static const rutas = '/api/rutas/';
  static String rutaById(String id) => '/api/rutas/$id/';
  static String rutaAsignarRepartidor(String id) =>
      '/api/rutas/$id/asignar_repartidor/';
  static String rutaIniciar(String id) => '/api/rutas/$id/iniciar/';
  static String rutaCompletar(String id) => '/api/rutas/$id/completar/';
  static String rutaOptimizar(String id) => '/api/rutas/$id/optimizar/';

  static const paradas = '/api/paradas/';
  static const paradasPorRuta = '/api/paradas/por_ruta/';
  static String paradaById(String id) => '/api/paradas/$id/';

  static const tracking = '/api/tracking/';
  static String trackingByRepartidor(String id) => '/api/tracking/$id/';
}







