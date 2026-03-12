import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/auth_service.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {

  final nameController = TextEditingController();
  final usernameController = TextEditingController();
  final bioController = TextEditingController();
  final emailController = TextEditingController();

  String profileImage = "";
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  /// ================= LOAD USER DATA =================
  void loadUserData() async {

    final user = await AuthService.getStoredUser();

    if (user != null) {

      setState(() {
        nameController.text = user["name"]?.toString() ?? "";
        usernameController.text = user["username"]?.toString() ?? "";
        bioController.text = user["bio"]?.toString() ?? "";
        emailController.text = user["email"]?.toString() ?? "";
        profileImage = user["profileImage"]?.toString() ?? "";
      });

    }
  }

  /// ================= PICK IMAGE =================
  Future<void> pickImage() async {

    final picker = ImagePicker();

    final pickedFile =
        await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile == null) return;

    final response =
        await AuthService.uploadProfileImage(pickedFile);

    if (response != null && response["user"] != null) {

      final updatedUser = response["user"];

      setState(() {
        profileImage = updatedUser["profileImage"]?.toString() ?? "";
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Profile image updated"),
        ),
      );

    } else {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response?["message"] ?? "Image update failed"),
        ),
      );

    }

  }

  /// ================= SAVE PROFILE =================
  void saveProfile() async {

    setState(() {
      isLoading = true;
    });

    final response = await AuthService.updateProfile(
      name: nameController.text.trim(),
      username: usernameController.text.trim(),
      bio: bioController.text.trim(),
      email: emailController.text.trim(),
    );

    setState(() {
      isLoading = false;
    });

    if (response != null && response["user"] != null) {

      if (mounted) {
        Navigator.pop(context, response["user"]);
      }

    } else {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response?["message"] ?? "Update failed"),
        ),
      );

    }
  }

  /// ================= INPUT STYLE =================
  InputDecoration customInput(String label) {

    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.grey[100],
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  /// ================= DISPOSE =================
  @override
  void dispose() {

    nameController.dispose();
    usernameController.dispose();
    bioController.dispose();
    emailController.dispose();

    super.dispose();
  }

  /// ================= UI =================
  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.grey[100],

      body: Row(
        children: [

          /// ================= LEFT PANEL =================
          Container(
            width: 240,
            color: Colors.white,
            padding: const EdgeInsets.all(30),
            child: const Text(
              "Settings",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold
              ),
            ),
          ),

          /// ================= MAIN CONTENT =================
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: Container(

                  width: 650,
                  padding: const EdgeInsets.all(40),

                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),

                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      const Text(
                        "Edit Profile",
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold
                        ),
                      ),

                      const SizedBox(height: 40),

                      /// ================= PROFILE IMAGE =================
                      Center(
                        child: Column(
                          children: [

                            CircleAvatar(
                              radius: 60,
                              backgroundColor: Colors.grey[300],

                              backgroundImage: profileImage.isNotEmpty
                                  ? NetworkImage(
                                      "http://127.0.0.1:5000$profileImage?t=${DateTime.now().millisecondsSinceEpoch}"
                                    )
                                  : null,

                              child: profileImage.isEmpty
                                  ? const Icon(Icons.person, size: 60)
                                  : null,
                            ),

                            const SizedBox(height: 20),

                            SizedBox(
                              width: 180,

                              child: ElevatedButton(

                                onPressed: pickImage,

                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.black,

                                  padding: const EdgeInsets.symmetric(
                                      vertical: 14),

                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),

                                child: const Text(
                                  "Change Photo",
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ),

                          ],
                        ),
                      ),

                      const SizedBox(height: 50),

                      /// ================= FORM =================

                      TextField(
                        controller: nameController,
                        decoration: customInput("Name"),
                      ),

                      const SizedBox(height: 20),

                      TextField(
                        controller: usernameController,
                        decoration: customInput("Username"),
                      ),

                      const SizedBox(height: 20),

                      TextField(
                        controller: bioController,
                        maxLines: 3,
                        decoration: customInput("Bio"),
                      ),

                      const SizedBox(height: 20),

                      TextField(
                        controller: emailController,
                        decoration: customInput("Email"),
                      ),

                      const SizedBox(height: 50),

                      /// ================= SAVE BUTTON =================
                      Align(
                        alignment: Alignment.centerRight,

                        child: SizedBox(
                          width: 200,

                          child: ElevatedButton(

                            onPressed: isLoading ? null : saveProfile,

                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,

                              padding: const EdgeInsets.symmetric(
                                  vertical: 16),

                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),

                            child: isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text(
                                    "Save Changes",
                                    style: TextStyle(color: Colors.white),
                                  ),
                          ),
                        ),
                      ),

                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}