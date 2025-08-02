import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:students_app/data/model/course_model.dart';
import 'package:students_app/domain/model/course_entity.dart';
import 'package:students_app/domain/usecases/random_image_picker.dart';
import 'package:students_app/ui/components/home_components.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late RandomImagePicker _imagePicker;

  final List<String> _imageAssets = [
    "bag.png",
    "bookmark.png",
    "bulb.png",
    "calendar.png",
    "chemical.png",
    "file.png",
    "microphone.png",
    "notebool.png",
    "pause.png",
    "pawn.png",
    "pencil.png",
    "rocket.png",
    "thumbs-up.png",
    "weight.png",
  ];

  @override
  void initState() {
    super.initState();
    _imagePicker = RandomImagePicker(images: _imageAssets);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 235, 236, 236),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10.0, 0, 10.0, 0),
          child: Column(
            children: [
              SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "My Courses",
                    style: TextStyle(fontFamily: "poppins", fontSize: 29),
                  ),
                  SizedBox(height: 20),
                  IconButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder:
                            (context) => AlertDialog(
                              content: Text(
                                "Are you sure you want to Sign Out?",
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    FirebaseAuth.instance.signOut();
                                    Navigator.pop(context);
                                  },
                                  child: Text(
                                    "Confirm",
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                              ],
                            ),
                      );
                    },
                    icon: Icon(Icons.person_off_outlined),
                  ),
                ],
              ),
              SizedBox(height: 10),
              Expanded(
                child: ListView.builder(
                  itemCount: CourseModel.getAllCourses(0).length,
                  itemBuilder: (context, index) {
                    final Course courseItem =
                        CourseModel.getAllCourses(0)[index];
                    return HomeComponentsWidget(
                      details: courseItem,
                      funct: () {
                        Navigator.pushNamed(
                          context,
                          '/details',
                          arguments: courseItem,
                        );
                      },
                      img: _imagePicker.pickRandomImage()!,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
