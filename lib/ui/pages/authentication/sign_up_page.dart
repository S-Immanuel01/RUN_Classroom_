import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:students_app/data/constants/colours.dart';
import 'package:students_app/ui/components/text_editing_field.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool isLoading = false;

  Future<void> signUp() async {
    if (nameController.text.isNotEmpty &&
        emailController.text.isNotEmpty &&
        passwordController.text.isNotEmpty) {
      setState(() => isLoading = true);
      try {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      } finally {
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          FirebaseAuth.instance.currentUser!.updateDisplayName(
            nameController.text.trim(),
          );
          Navigator.pushReplacementNamed(context, '/registerDetails');
        }
      }
      // sign in
    } else {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Ensure you fill all fields")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final Size screenParam = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: Colours.primary,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        SizedBox(height: screenParam.height * .12),
                        const Text(
                          'Create an account',
                          style: TextStyle(
                            fontSize: 26,
                            color: Colors.white,
                            fontFamily: 'poppins',
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          'Start registering for your courses from the comfort of your hostel',
                          style: TextStyle(
                            color: Colors.white,
                            fontFamily: 'poppins',
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: screenParam.height * .05),

                    Column(
                      spacing: screenParam.height * .03,
                      children: <Widget>[
                        // user name
                        TextEditingField(
                          controller: nameController,
                          hintText: "Immanuel",
                          label: "User name",
                          isDisplayName: true,
                          icon: Icon(Icons.person),
                        ),

                        // email
                        TextEditingField(
                          controller: emailController,
                          hintText: "jamies@gmail.com",
                          label: "Email",
                          isDisplayName: false,
                          icon: Icon(Icons.email),
                        ),

                        //password
                        TextEditingField(
                          controller: passwordController,
                          hintText: "*******",
                          label: "Password",
                          isDisplayName: false,
                          icon: Icon(Icons.lock),
                          isPassword: true,
                        ),
                      ],
                    ),

                    SizedBox(height: screenParam.height * .14),
                    Center(
                      child: ElevatedButton(
                        child: const Text('SignUp'),
                        onPressed: () {
                          signUp();
                        },
                      ),
                    ),

                    SizedBox(height: screenParam.height * .06),

                    // text to user
                    Divider(color: Colors.white, thickness: 0.1),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        const Text(
                          'Dont have an account?',
                          style: TextStyle(
                            color: Colors.white,
                            fontFamily: 'poppins',
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pushReplacementNamed(context, '/signin');
                          },
                          child: const Text(
                            'Sign In',
                            style: TextStyle(
                              color: Colors.white,
                              fontFamily: 'poppins',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                if (isLoading) CircularProgressIndicator(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
