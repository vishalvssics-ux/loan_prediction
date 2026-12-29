import '../../../loan_prediction/domain/entities/prediction_result.dart';

abstract class AssessmentHistoryRepository {
  List<PredictionResult> getHistory();
  void addRecord(PredictionResult result);
}
