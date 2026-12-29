import '../../../loan_prediction/domain/entities/prediction_result.dart';
import '../repositories/assessment_history_repository.dart';

class GetAssessmentHistoryUseCase {
  const GetAssessmentHistoryUseCase(this.repository);
  final AssessmentHistoryRepository repository;

  List<PredictionResult> call() => repository.getHistory();
}
