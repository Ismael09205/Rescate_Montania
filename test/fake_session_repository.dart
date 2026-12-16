import 'package:rescate_montania/core/session/domain/app_role.dart';
import 'package:rescate_montania/core/session/domain/session_repository.dart';

/// Repositorio en memoria para las pruebas.
class FakeSessionRepository implements SessionRepository {
  FakeSessionRepository([this.savedRole]);

  AppRole? savedRole;

  @override
  Future<AppRole?> loadRole() async => savedRole;

  @override
  Future<void> saveRole(AppRole role) async => savedRole = role;

  @override
  Future<void> clearRole() async => savedRole = null;
}
