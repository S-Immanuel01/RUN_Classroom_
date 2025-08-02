import 'package:students_app/data/repository/course.dart';
import 'package:students_app/domain/model/course_entity.dart';

class CourseModel {
  final String title;
  final String code;
  final String unit;
  final String type;
  static final List<String> semesters = ['First', 'Second'];
  static List<String> courseIndex = [];
  static final List<Course> _courses = [];
  final int semester = 0; // this gives first

  CourseModel({
    required this.title,
    required this.code,
    required this.type,
    required this.unit,
  });

  static Course fromJson(Map<String, dynamic> json) {
    return Course(
      code: json['code'],
      title: json['title'],
      unit: json['unit'],
      type: json['type'],
    );
  }

  /// semester should be First or Second
  static List<Course> getAllCourses(int semester) {
    for (var i = 0; i < courses.length; i++) {
      courseIndex =
          courses[i][semesters[semester]].keys.toList() as List<String>;
      for (var j = 0; j < courseIndex.length; j++) {
        // ignore: no_leading_underscores_for_local_identifiers
        final String _course = courseIndex[j];
        final Course model = CourseModel.fromJson(
          courses[i][semesters[semester]][_course],
        );

        if (!_courses.contains(model)) {
          _courses.add(model);
        }
      }
    }
    return _courses;
  }
}
