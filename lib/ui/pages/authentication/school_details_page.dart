import 'package:flutter/material.dart';
import 'package:students_app/data/constants/colours.dart';
import 'package:students_app/domain/model/student.dart';

class SchoolDetailsPage extends StatefulWidget {
  const SchoolDetailsPage({super.key});

  @override
  State<SchoolDetailsPage> createState() => _SchoolDetailsPageState();
}

class _SchoolDetailsPageState extends State<SchoolDetailsPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _faculty = TextEditingController();
  final TextEditingController _department = TextEditingController();
  final TextEditingController _level = TextEditingController();
  @override
  Widget build(BuildContext context) {
    Size screenParam = MediaQuery.of(context).size;
    final Student detail =
        ModalRoute.of(context)!.settings.arguments as Student;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 0, 0),
              child: Text(
                "School Registeration Details",
                style: TextStyle(
                  fontFamily: 'poppins',
                  fontSize: 23,
                  color: Colours.primary,
                ),
              ),
            ),
            SizedBox(height: screenParam.height * .04),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(
                  'assets/images/school-reg-flow.png',
                  height: screenParam.height * .7,
                ),
                Expanded(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      spacing: 30,
                      children: [
                        SizedBox(height: screenParam.height * .02),
                        TextFormField(
                          controller: _faculty,
                          decoration: InputDecoration(labelText: "Faculty"),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your faculty';
                            }
                            return null;
                          },
                          onChanged: (value) => _faculty.text = value,
                          textCapitalization: TextCapitalization.words,
                        ),
                        TextFormField(
                          controller: _department,
                          decoration: InputDecoration(
                            labelText: "Department",
                            hintText: "Computer Engineering",
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your department';
                            }
                            return null;
                          },
                          onChanged: (value) => _department.text = value,
                          textCapitalization: TextCapitalization.characters,
                        ),
                        TextFormField(
                          controller: _level,
                          decoration: InputDecoration(
                            labelText: "Level",
                            hintText: "500",
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your Current academic Level';
                            }
                            return null;
                          },
                          onChanged: (value) => _level.text = value,
                          textCapitalization: TextCapitalization.characters,
                          keyboardType: TextInputType.number,
                        ),

                        SizedBox(height: screenParam.height * .25),
                        Row(
                          children: [
                            SizedBox(width: screenParam.width * .15),
                            MaterialButton(
                              onPressed: () {
                                if (_formKey.currentState?.validate() ??
                                    false) {
                                  _formKey.currentState?.save();
                                  Navigator.pushNamed(
                                    context,
                                    '/registerFace',
                                    arguments: Student(
                                      name: detail.name,
                                      embeddings: [],
                                      matriculationNumber:
                                          detail.matriculationNumber,
                                      faculty: _faculty.text.trim(),
                                      department: _department.text.trim(),
                                      level: _level.text.trim(),
                                    ),
                                  );
                                }
                              },
                              color: Colours.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Text(
                                "Submit",
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Spacer(),
            // enter details as specified in your ID card
            Column(
              children: [
                const Divider(),
                Text(
                  "Enter details as specified on your ID card",
                  style: TextStyle(fontFamily: 'poppins'),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
