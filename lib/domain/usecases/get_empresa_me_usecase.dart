import '../entities/empresa_entity.dart';
import '../repositories/empresas_repository.dart';

class GetEmpresaMeUseCase {
  const GetEmpresaMeUseCase(this._repository);

  final EmpresasRepository _repository;

  Future<EmpresaEntity> call() {
    return _repository.getMe();
  }
}
