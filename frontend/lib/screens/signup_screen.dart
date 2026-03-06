import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  String message = "";
  bool loading = false;

  // 🔹 Email validation
  bool isValidEmail(String email) {
    final emailRegex =
        RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(email);
  }

  // 🔹 Password validation
  bool isValidPassword(String password) {
    final passwordRegex =
        RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d).{6,}$');
    return passwordRegex.hasMatch(password);
  }

  void signupUser() async {

    print("Signup button clicked");

    String name = nameController.text.trim();
    String email = emailController.text.trim();

    String password =
        passwordController.text.replaceAll(" ", "").trim();

    print("Entered Password: $password");

    // 🔴 Empty check
    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      setState(() {
        message = "All fields are required";
      });
      return;
    }

    // 🔴 Email format check
    if (!isValidEmail(email)) {
      setState(() {
        message = "Enter a valid email (must contain @)";
      });
      return;
    }

    // 🔴 Password strength check
    if (!isValidPassword(password)) {
      setState(() {
        message =
            "Password must contain:\n• 1 uppercase\n• 1 lowercase\n• 1 number\n• minimum 6 characters";
      });
      return;
    }

    try {

      setState(() {
        loading = true;
        message = "";
      });

      final response =
          await AuthService.signup(name, email, password);

      print("Signup response: $response");

      setState(() {
        loading = false;
      });

      if (response["message"] ==
          "User registered successfully") {

        Navigator.pushReplacementNamed(context, "/login");

      } else {

        setState(() {
          message = response["message"] ?? "Signup failed";
        });

      }

    } catch (e) {

      setState(() {
        loading = false;
        message = "Something went wrong";
      });

      print("Signup error: $e");

    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.grey[200],

      body: Center(
        child: Container(

          width: 420,
          padding: const EdgeInsets.all(30),

          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              )
            ],
          ),

          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              const Icon(
                Icons.person_add,
                size: 60,
                color: Colors.grey,
              ),

              const SizedBox(height: 20),

              const Text(
                "Create an Account",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold
                ),
              ),

              const SizedBox(height: 5),

              const Text(
                "Join our community today!",
                style: TextStyle(color: Colors.grey),
              ),

              const SizedBox(height: 25),

              /// NAME
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: "Full Name",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              /// EMAIL
              TextField(
                controller: emailController,
                decoration: InputDecoration(
                  labelText: "Email",
                  hintText: "you@example.com",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              /// PASSWORD
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: "Password",
                  hintText:
                      "Uppercase, lowercase & digit required",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              /// BUTTON
              SizedBox(
                width: double.infinity,
                height: 45,

                child: ElevatedButton(

                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),

                  onPressed: loading ? null : signupUser,

                  child: loading
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        )
                      : const Text(
                          "Create Account",
                          style: TextStyle(
                            color: Colors.white
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 15),

              /// ERROR MESSAGE
              if (message.isNotEmpty)
                Text(
                  message,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),

              const SizedBox(height: 10),

              /// LOGIN BUTTON
              TextButton(
                onPressed: () {
                  Navigator.pushReplacementNamed(
                      context, "/login");
                },
                child: const Text(
                  "Already have an account? Sign in",
                  style: TextStyle(color: Colors.black),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}