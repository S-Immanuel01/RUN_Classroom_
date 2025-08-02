import 'package:flutter/material.dart';
import 'package:students_app/data/constants/colours.dart';
import 'package:students_app/domain/model/student.dart';

class PersonalDetailsPage extends StatefulWidget {
  const PersonalDetailsPage({super.key});

  @override
  State<PersonalDetailsPage> createState() => _PersonalDetailsPageState();
}

class _PersonalDetailsPageState extends State<PersonalDetailsPage> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController _nameController = TextEditingController();
  TextEditingController _matController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    Size screenParam = MediaQuery.of(context).size;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: screenParam.height * .07),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 0, 0),
                child: Text(
                  "Personal Details",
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
                    'assets/images/personal-reg-flow.png',
                    height: screenParam.height * .7,
                  ),
                  Expanded(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        spacing: 30,
                        children: [
                          SizedBox(height: screenParam.height * .05),
                          TextFormField(
                            controller: _nameController,
                            decoration: InputDecoration(labelText: "Name"),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your name';
                              }
                              return null;
                            },
                            onChanged: (value) => _nameController.text = value,
                            textCapitalization: TextCapitalization.words,
                          ),
                          TextFormField(
                            controller: _matController,
                            decoration: InputDecoration(
                              labelText: "Matriculation Number",
                              hintText: "RUN/CPE/21/12***",
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your matric number';
                              }
                              return null;
                            },
                            onChanged: (value) => _matController.text = value,
                            textCapitalization: TextCapitalization.characters,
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
                                      '/schoolDetails',
                                      arguments: Student(
                                        name: _nameController.text.trim(),
                                        embeddings: [],
                                        matriculationNumber:
                                            _matController.text.trim(),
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
      ),
    );
  }
}
