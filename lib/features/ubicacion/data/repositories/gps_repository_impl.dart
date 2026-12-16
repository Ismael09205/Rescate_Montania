import '../../../../core/location/geo_position.dart';
import '../../domain/entities/location_access.dart';
import '../../domain/repositories/gps_repository.dart';
import '../datasources/geolocator_data_source.dart';

class GpsRepositoryImpl implements GpsRepository {
  const GpsRepositoryImpl(this._dataSource);

  final GeolocatorDataSource _dataSource;

  @override
  Future<LocationAccess> requestAccess({required bool ask}) =>
      _dataSource.requestAccess(ask: ask);

  @override
  Stream<GeoPosition> watchPositions() => _dataSource.watchPositions();

  @override
  Stream<bool> watchServiceEnabled() => _dataSource.watchServiceEnabled();

  @override
  Future<void> openSettings(LocationAccess access) =>
      _dataSource.openSettings(access);
}
