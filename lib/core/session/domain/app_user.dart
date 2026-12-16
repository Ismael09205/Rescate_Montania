import 'app_role.dart';

/// Usuario quemado de la demostración.
class AppUser {
  const AppUser({
    required this.id,
    required this.role,
    required this.displayName,
  });

  final String id;
  final AppRole role;
  final String displayName;
}
