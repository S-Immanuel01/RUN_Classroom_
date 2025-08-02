import 'package:camera/camera.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:students_app/firebase_options.dart';
import 'package:students_app/ui/pages/authentication/register_face_page.dart';
import 'package:students_app/ui/pages/authentication/personal_details_page.dart';
import 'package:students_app/ui/pages/authentication/registeration_details_page.dart';
import 'package:students_app/ui/pages/authentication/school_details_page.dart';
import 'package:students_app/ui/pages/authentication/sign_in_page.dart';
import 'package:students_app/ui/pages/authentication/sign_up_page.dart';
import 'package:students_app/ui/pages/course_details.dart';
import 'package:students_app/ui/pages/home_screen.dart';
import 'package:students_app/ui/pages/main_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await availableCameras();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(statusBarColor: Colors.white),
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => MainPage(),
        '/signin': (context) => SignInPage(),
        '/signup': (context) => SignUpPage(),
        '/personalDetails': (context) => PersonalDetailsPage(),
        '/schoolDetails': (context) => SchoolDetailsPage(),
        '/registerFace': (context) => RegisterFacePage(),
        '/registerDetails': (context) => RegisterationDetailsPage(),
        '/home': (context) => HomeScreen(),
        '/details': (context) => CourseDetails(),
      },
    );
  }
}
