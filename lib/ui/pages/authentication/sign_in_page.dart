import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:students_app/data/constants/colours.dart';
import 'package:students_app/ui/components/text_editing_field.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool isLoading = false;

  Future<void> signIn() async {
    if (nameController.text.isNotEmpty &&
        emailController.text.isNotEmpty &&
        passwordController.text.isNotEmpty) {
      setState(() => isLoading = true);
      try {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
        setState(() => isLoading = false);
      } finally {
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          FirebaseAuth.instance.currentUser!.updateDisplayName(
            nameController.text.trim(),
          );
          Navigator.pushReplacementNamed(context, "/registerDetails");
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
                          'Welcome Back',
                          style: TextStyle(
                            fontSize: 26,
                            color: Colors.white,
                            fontFamily: 'poppins',
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          'Enter your details and pick off from where you stopped',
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
                          label: "Username",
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
                        child: const Text('Login'),
                        onPressed: () {
                          signIn();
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
                            Navigator.pushReplacementNamed(context, '/signup');
                          },
                          child: const Text(
                            'Sign Up',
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
