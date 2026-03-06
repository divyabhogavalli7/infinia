import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';

class AuthService {

  static const baseUrl = "http://127.0.0.1:5000/api";

  // ================= SIGNUP =================
  static Future signup(name, email, password) async {

    final res = await http.post(
      Uri.parse("$baseUrl/auth/register"), // ✅ FIXED ROUTE
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "name": name,
        "email": email,
        "password": password
      }),
    );

    print("Signup raw response: ${res.body}");

    return jsonDecode(res.body);
  }

  // ================= LOGIN =================
  static Future login(email, password) async {

    final res = await http.post(
      Uri.parse("$baseUrl/auth/login"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "email": email,
        "password": password
      }),
    );

    final data = jsonDecode(res.body);

    print("LOGIN RESPONSE: $data");

    // SAVE USER
    if (data["user"] != null) {

      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        "user",
        jsonEncode(data["user"]),
      );

    }

    return data;
  }

  // ================= GET STORED USER =================
  static Future<Map<String, dynamic>?> getStoredUser() async {

    final prefs = await SharedPreferences.getInstance();

    final userString = prefs.getString("user");

    if (userString == null) {
      print("NO USER STORED");
      return null;
    }

    return jsonDecode(userString);

  }

  // ================= LOGOUT =================
  static Future logout() async {

    final prefs = await SharedPreferences.getInstance();

    await prefs.remove("user");

  }

  // ================= UPLOAD PROFILE IMAGE =================
  static Future uploadProfileImage(XFile image) async {

    final user = await getStoredUser();

    if (user == null) return {"message": "User not found"};

    var request = http.MultipartRequest(
      "PUT",
      Uri.parse("$baseUrl/users/update"),
    );

    request.fields["userId"] = user["_id"];

    final bytes = await image.readAsBytes();

    request.files.add(
      http.MultipartFile.fromBytes(
        "profileImage",
        bytes,
        filename: image.name,
      ),
    );

    var response = await request.send();
    var res = await http.Response.fromStream(response);

    var data = jsonDecode(res.body);

    if (data["user"] != null) {

      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        "user",
        jsonEncode(data["user"]),
      );

    }

    return data;
  }

  // ================= UPDATE PROFILE =================
  static Future updateProfile({
    required String name,
    required String username,
    required String bio,
    required String email,
  }) async {

    final user = await getStoredUser();

    if (user == null) return {"message": "User not found"};

    final res = await http.put(
      Uri.parse("$baseUrl/users/update"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "userId": user["_id"],
        "name": name,
        "username": username,
        "bio": bio,
        "email": email,
      }),
    );

    final data = jsonDecode(res.body);

    if (data["user"] != null) {

      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        "user",
        jsonEncode(data["user"]),
      );

    }

    return data;
  }

}