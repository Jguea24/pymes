import '../../domain/entities/empresa_entity.dart';
import '../../domain/repositories/empresas_repository.dart';
import '../datasources/empresas_remote_ds.dart';
import '../mappers/empresa_mapper.dart';

class EmpresasRepositoryImpl implements EmpresasRepository {
  EmpresasRepositoryImpl(this._remoteDataSource);

  final EmpresasRemoteDataSource _remoteDataSource;

  @override
  Future<EmpresaEntity> getMe() async {
    final empresa = await _remoteDataSource.getMe();
    return empresaToEntity(empresa);
  }
}
