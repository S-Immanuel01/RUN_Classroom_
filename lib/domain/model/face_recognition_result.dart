import 'package:students_app/domain/model/face_model.dart';

class FaceRecognitionResult {
  final bool recognized;
  final double distance;
  final FaceModel? faceModel;
  final List<double>? embedding;

  FaceRecognitionResult({
    required this.recognized,
    required this.distance,
    this.faceModel,
    this.embedding,
  });
}
