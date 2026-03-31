import '../entities/empresa_entity.dart';

abstract class EmpresasRepository {
  Future<EmpresaEntity> getMe();
}
