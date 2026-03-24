class ApiPaths {
  ApiPaths._();

  static const authRegister = '/auth/register/';
  static const authLogin = '/auth/login/';
  static const authRefresh = '/auth/refresh/';

  static const routes = '/routes/';
  static String routeById(int id) => '/routes/$id/';

  static const deliveryPoints = '/delivery-points/';
  static String deliveryPointUpdateStatus(int id) =>
      '/delivery-points/$id/update_status/';

  static const deliveryProofs = '/delivery-proofs/';

  static const tracking = '/tracking/';
}
