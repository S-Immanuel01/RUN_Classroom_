import 'package:students_app/domain/model/student.dart';

abstract class StudentDbRepo {
  // pushing to firebase
  Future<void> uploadStudentDetails(Student student);
}
