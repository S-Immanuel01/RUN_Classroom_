import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:students_app/ui/pages/authentication/register_face_page.dart';
import 'package:students_app/ui/pages/authentication/sign_in_page.dart';
import 'package:students_app/ui/pages/home_screen.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: ((context, snapshot) {
        // FirebaseAuth.instance.signOut();
        if (snapshot.hasData) {
          return HomeScreen();
        } else {
          return SignInPage();
        }
      }),
    );
  }
}
