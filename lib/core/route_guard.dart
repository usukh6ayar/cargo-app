import '../models/app_user.dart';

// router-iin redirect. null = hayag hevend, ugui bol shiljih hayag
String? guard({
  required bool restoring,
  required UserRole? role,
  required String location,
}) {
  if (restoring) return location == '/splash' ? null : '/splash';

  final isAuthPage = location == '/login' || location == '/register';
  if (role == null) return isAuthPage ? null : '/login';

  final home = role == UserRole.admin ? '/admin' : '/user';
  if (isAuthPage || location == '/splash') return home;

  // user /admin ruu, admin /user ruu orj chadahgui
  if (location.startsWith('/admin') && role != UserRole.admin) return home;
  if (location.startsWith('/user') && role != UserRole.user) return home;
  return null;
}
