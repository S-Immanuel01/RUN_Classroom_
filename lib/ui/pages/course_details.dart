import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:students_app/data/constants/colours.dart';
import 'package:students_app/domain/model/course_entity.dart';

// Sample attendance data structure
class AttendanceRecord {
  final String studentName;
  final Map<DateTime, bool> attendance;

  AttendanceRecord(this.studentName, this.attendance);
}

class CourseDetails extends StatefulWidget {
  const CourseDetails({super.key});

  @override
  State<CourseDetails> createState() => _CourseDetailsState();
}

class _CourseDetailsState extends State<CourseDetails> {
  // Sample data for demonstration (replace with your actual data source)
  final List<AttendanceRecord> _attendanceRecords = [
    AttendanceRecord('John Doe', {
      DateTime(2025, 7, 1): true,
      DateTime(2025, 7, 2): false,
      DateTime(2025, 7, 3): true,
      DateTime(2025, 7, 4): true,
      DateTime(2025, 7, 5): false,
    }),
    AttendanceRecord('Jane Smith', {
      DateTime(2025, 7, 1): true,
      DateTime(2025, 7, 2): true,
      DateTime(2025, 7, 3): false,
      DateTime(2025, 7, 4): true,
      DateTime(2025, 7, 5): true,
    }),
    AttendanceRecord('Alice Johnson', {
      DateTime(2025, 7, 1): false,
      DateTime(2025, 7, 2): true,
      DateTime(2025, 7, 3): true,
      DateTime(2025, 7, 4): false,
      DateTime(2025, 7, 5): true,
    }),
  ];

  @override
  Widget build(BuildContext context) {
    final Course _course = ModalRoute.of(context)!.settings.arguments as Course;
    final dateFormatter = DateFormat('dd/MM');

    // Get unique dates from attendance records
    final dates =
        _attendanceRecords
            .expand((record) => record.attendance.keys)
            .toSet()
            .toList()
          ..sort();

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 228, 228, 228),
      appBar: AppBar(
        title: Text(_course.title),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Summary Information
              Container(
                width: double.maxFinite,
                padding: EdgeInsets.all(10),
                margin: EdgeInsets.fromLTRB(0, 0, 0, 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Course: ${_course.title}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Total Classes: ${dates.length}',
                      style: const TextStyle(fontSize: 14),
                    ),
                    Text(
                      'Eligibility Threshold: 60% attendance',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
              // Attendance Table
              Container(
                padding: EdgeInsets.all(10),
                margin: EdgeInsets.fromLTRB(0, 0, 0, 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  // borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "REDEEMER'S UNIVERSITY",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "FACULTY OF ENGINEERING",
                      style: TextStyle(color: Colors.black, fontSize: 17),
                    ),
                    Text(
                      "${_course.title}",
                      style: TextStyle(color: Colours.primary, fontSize: 17),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 20),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        border: TableBorder.all(color: Colors.black),
                        headingRowColor: WidgetStateProperty.all(
                          Colors.transparent,
                        ),
                        dataRowColor: WidgetStateProperty.resolveWith((states) {
                          return states.contains(WidgetState.selected)
                              ? Colors.blue[50]
                              : Colors.white;
                        }),
                        columns: [
                          DataColumn(
                            label: Text(
                              'Student',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          ...dates.map(
                            (date) => DataColumn(
                              label: Text(
                                dateFormatter.format(date),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'Total',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'Missed',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ],
                        rows:
                            _attendanceRecords.asMap().entries.map((entry) {
                              final record = entry.value;
                              final totalClasses = dates.length;
                              final totalAttendance =
                                  record.attendance.values
                                      .where((present) => present)
                                      .length;
                              final missedClasses =
                                  totalClasses - totalAttendance;

                              return DataRow(
                                color: WidgetStateProperty.all(
                                  entry.key % 2 == 0
                                      ? Colors.grey[100]
                                      : Colors.white,
                                ),
                                cells: [
                                  DataCell(Text(record.studentName)),
                                  ...dates.map(
                                    (date) => DataCell(
                                      Icon(
                                        record.attendance[date] == true
                                            ? Icons.check_circle
                                            : Icons.cancel,
                                        color:
                                            record.attendance[date] == true
                                                ? Colors.grey
                                                : Colors.red,
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Text('$totalAttendance/$totalClasses'),
                                  ),
                                  DataCell(Text('$missedClasses')),
                                ],
                              );
                            }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
