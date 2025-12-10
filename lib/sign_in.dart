import 'package:codegurucool/dashboard.dart';
import 'package:codegurucool/sign_up.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';


class SignIn extends StatefulWidget {
  const SignIn({super.key});

  @override
  State<SignIn> createState() => _SignInState();
}

class _SignInState extends State<SignIn> {
   final TextEditingController email = TextEditingController();
  final TextEditingController password = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  // COLORS
  static const Color navyblue = Color(0xff0F172A);
  static const Color darkPurple = Color(0xff4C1D95);
  static const Color white = Colors.white;
  static const Color lightGrey = Color(0xffE5E7EB);
  // static const Color red = Color(0xffDC2626);

  Future<void> loginUser() async {
  if (!_formKey.currentState!.validate()) return;

  try {
    // Login user with Firebase Auth
    UserCredential userCredential =
        await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email.text.trim(),
      password: password.text.trim(),
    );

    if (!mounted) return;

    // Navigate to Dashboard
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const Dashboard()),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Login Successful!")),
    );

  } on FirebaseAuthException catch (e) {
    if (!mounted) return;

    String message = "Login failed";

    if (e.code == "wrong-password") {
      message = "Incorrect password";
    } else if (e.code == "user-not-found") {
      message = "No user found with this email";
    } else if (e.code == "invalid-email") {
      message = "Invalid email format";
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );

  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Unexpected Error: $e")),
    );
  }
}


  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;

    return Theme(
      data: Theme.of(context).copyWith(
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: white,
          prefixIconColor: darkPurple,
          hoverColor: Colors.transparent,
  focusColor: Colors.transparent,
          labelStyle: GoogleFonts.poppins(
              fontSize: 14, color: navyblue, fontWeight: FontWeight.w600),
          contentPadding:
              const EdgeInsets.symmetric(vertical: 23, horizontal: 16),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: lightGrey, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: navyblue, width: 1.6),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: navyblue,
            foregroundColor: white,
            padding: const EdgeInsets.symmetric(vertical: 20),
            minimumSize: const Size(double.infinity, 60),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            textStyle: GoogleFonts.poppins(
                fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ),

      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Stack(
            children: [
              Container(color: navyblue),

              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: width,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(40),
                        topRight: Radius.circular(40)),
                  ),

                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(40.0),

                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            Text(
                              "Sign In",
                              style: GoogleFonts.poppins(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: navyblue,
                              ),
                            ),
                            const SizedBox(height: 10),

                            Text("Welcome back!",
                                style: GoogleFonts.nunito(
                                    fontSize: 16, color: Colors.black87)),
                            const SizedBox(height: 30),

                            // EMAIL
                            TextFormField(
                              controller: email,
                              decoration: const InputDecoration(
                                labelText: "Email",
                                prefixIcon: Icon(Icons.email),
                              ),
                              validator: (v) =>
                                  !v!.contains("@") ? "Invalid email" : null,
                            ),

                            const SizedBox(height: 20),

                            // PASSWORD
                            TextFormField(
                              controller: password,
                              obscureText: true,
                              decoration: const InputDecoration(
                                labelText: "Password",
                                prefixIcon: Icon(Icons.lock),
                              ),
                              validator: (v) =>
                                  v!.isEmpty ? "Enter password" : null,
                            ),

                            const SizedBox(height: 35),

                            // SIGN IN BUTTON
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: loginUser,
                                child: const Text("Sign In"),
                              ),
                            ),

                            const SizedBox(height: 25),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text("Don't have an account?"),
                                TextButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) => const SignupScreen()),
                                    );
                                  },
                                  child: Text(
                                    "Sign Up",
                                    style: GoogleFonts.poppins(
                                      color: navyblue,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                )
                              ],
                            )
                          ],
                        ),
                      ),

                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}