import '../entities/tracking_entity.dart';
import '../entities/tracking_input_entity.dart';
import '../repositories/tracking_repository.dart';

class CreateTrackingUseCase {
  const CreateTrackingUseCase(this._repository);

  final TrackingRepository _repository;

  Future<TrackingEntity> call(TrackingInputEntity input) {
    return _repository.createTracking(input);
  }
}

