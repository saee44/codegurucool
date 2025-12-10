import 'package:codegurucool/dashboard.dart';
import 'package:codegurucool/sign_in.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController username = TextEditingController();
  final TextEditingController email = TextEditingController();
  final TextEditingController phone = TextEditingController();
  final TextEditingController password = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  // COLORS
  static const Color navyblue = Color(0xff0F172A);
  static const Color darkPurple = Color(0xff4C1D95);
  static const Color white = Colors.white;
  static const Color lightGrey = Color(0xffE5E7EB);
  static const Color red = Color(0xffDC2626);

  // MULTI-SELECT batches (Updated List)
  Map<String, bool> batchOptions = {
    "JFS1": false,
    "JFS2": false,
    "DSML": false,
    "Flutter": false,
  };

  Future<void> signupUser() async {
    if (!_formKey.currentState!.validate()) return;

    // Check if any batch is selected
    bool anySelected = batchOptions.containsValue(true);

    if (!anySelected) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select at least one batch")),
      );
      return;
    }

    try {
      // Create user in Firebase Authentication
      UserCredential userCredential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.text.trim(),
        password: password.text.trim(),
      );

      String uid = userCredential.user!.uid;

      // Get selected batches
      List<String> selectedBatches = batchOptions.entries
          .where((entry) => entry.value)
          .map((entry) => entry.key)
          .toList();

      // Save user data in Firestore
      await FirebaseFirestore.instance.collection("users").doc(uid).set({
        "username": username.text.trim(),
        "email": email.text.trim(),
        "batches": selectedBatches,
        "createdAt": DateTime.now(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Account created successfully!")),
      );

      // Navigate to Dashboard
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const Dashboard()),
      );
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Firebase Error: ${e.message}")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Unknown Error: $e")),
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
          hoverColor: Colors.transparent,
          focusColor: Colors.transparent,
          prefixIconColor: darkPurple,
          labelStyle: GoogleFonts.poppins(
            fontSize: 14,
            color: navyblue,
            fontWeight: FontWeight.w600,
          ),
          hintStyle: GoogleFonts.poppins(fontSize: 14, color: Colors.grey),
          floatingLabelStyle: const TextStyle(color: navyblue),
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
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: red, width: 1.2),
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
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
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
                    color: white,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(40),
                      topRight: Radius.circular(40),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 30,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(40.0),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              "Sign Up",
                              style: GoogleFonts.poppins(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: navyblue,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              "Let’s create your account!",
                              style: GoogleFonts.nunito(
                                fontSize: 16,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 30),

                            // USERNAME
                            TextFormField(
                              controller: username,
                              decoration: const InputDecoration(
                                labelText: "Username",
                                prefixIcon: Icon(Icons.person),
                              ),
                              validator: (v) =>
                                  v!.isEmpty ? "Enter username" : null,
                            ),
                            const SizedBox(height: 20),

                            // EMAIL
                            TextFormField(
                              controller: email,
                              decoration: const InputDecoration(
                                labelText: "Email",
                                prefixIcon: Icon(Icons.email),
                              ),
                              validator: (v) => !v!.contains("@")
                                  ? "Enter valid email"
                                  : null,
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
                                  v!.length < 6 ? "Password too short" : null,
                            ),

                            const SizedBox(height: 30),

                            // === NEW BATCH SELECTION UI ===
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                "Select Batch",
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: navyblue,
                                ),
                              ),
                            ),
                            const SizedBox(height: 15),

                            // Interactive Chips (Wrap Widget)
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Wrap(
                                spacing: 12, // Horizontal gap
                                runSpacing: 12, // Vertical gap
                                children: batchOptions.keys.map((batch) {
                                  bool isSelected = batchOptions[batch]!;
                                  return GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        batchOptions[batch] = !isSelected;
                                      });
                                    },
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 200),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 24, vertical: 12),
                                      decoration: BoxDecoration(
                                        color: isSelected ? navyblue : white,
                                        borderRadius: BorderRadius.circular(30),
                                        border: Border.all(
                                          color: isSelected
                                              ? navyblue
                                              : lightGrey,
                                          width: 1.5,
                                        ),
                                        boxShadow: isSelected
                                            ? [
                                                BoxShadow(
                                                  color: navyblue
                                                      .withOpacity(0.3),
                                                  blurRadius: 8,
                                                  offset: const Offset(0, 4),
                                                )
                                              ]
                                            : [],
                                      ),
                                      child: Text(
                                        batch,
                                        style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: isSelected ? white : navyblue,
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                            // =================================

                            const SizedBox(height: 40),

                            // SIGN UP BUTTON
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: signupUser,
                                child: const Text("Sign Up"),
                              ),
                            ),

                            const SizedBox(height: 30),

                            // SIGN IN LINK
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text("Already have an account?"),
                                TextButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const SignIn(),
                                      ),
                                    );
                                  },
                                  child: Text(
                                    "Sign In",
                                    style: GoogleFonts.poppins(
                                      color: navyblue,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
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