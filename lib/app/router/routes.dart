class AppRoutes {
  const AppRoutes._();
  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const resetPassword = '/reset-password';
  static const verify = '/verify';
  static const activation = '/activation';
  static const home = '/home';

  static const publicRoutes = {
    login,
    register,
    forgotPassword,
    resetPassword,
    verify,
    activation,
  };
}
