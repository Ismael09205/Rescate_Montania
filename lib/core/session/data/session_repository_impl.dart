import '../domain/app_role.dart';
import '../domain/session_repository.dart';
import 'session_local_data_source.dart';

class SessionRepositoryImpl implements SessionRepository {
  const SessionRepositoryImpl(this._dataSource);

  final SessionLocalDataSource _dataSource;

  @override
  Future<AppRole?> loadRole() async {
    final stored = await _dataSource.readRole();
    for (final role in AppRole.values) {
      if (role.name == stored) return role;
    }
    return null;
  }

  @override
  Future<void> saveRole(AppRole role) => _dataSource.writeRole(role.name);

  @override
  Future<void> clearRole() => _dataSource.deleteRole();
}
