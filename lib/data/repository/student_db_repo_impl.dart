import 'package:firebase_auth/firebase_auth.dart';
import 'package:students_app/data/abs_repo/student_db_repo.dart';
import 'package:students_app/domain/model/student.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StudentDbRepoImpl extends StudentDbRepo {
  final db = FirebaseFirestore.instance;

  // data i am adding is
  /*
  * { name and embedding for now}
  **/

  @override
  Future<void> uploadStudentDetails(Student student) async {
    final User? user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      try {
        await db.collection('users').add(Student.toJson(student)); // test
        // await db.collection('users').doc(user.uid).set(Student.toJson(student));
        print("operation success");
      } catch (e) {
        print(e);
        rethrow;
      }
    }
  }
}
