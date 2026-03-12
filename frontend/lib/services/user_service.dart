import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class UserService {

  static const String baseUrl = "http://127.0.0.1:5000/api/users";

  static Future updateProfile(
      String id,
      String username,
      String bio,
      File? image,
      ) async {

    var request = http.MultipartRequest(
        "PUT",
        Uri.parse("$baseUrl/update")
    );

    request.fields["userId"] = id;
    request.fields["username"] = username;
    request.fields["bio"] = bio;

    if (image != null) {
      request.files.add(
        await http.MultipartFile.fromPath("profilePic", image.path),
      );
    }

    await request.send();
  }


  static Future getUser(String id) async {

    final res = await http.get(Uri.parse("$baseUrl/$id"));

    return jsonDecode(res.body);
  }

}
static Future<List> getSuggestions(String userId) async {

  final res = await http.get(
    Uri.parse("$baseUrl/users/suggestions/$userId"),
  );

  if(res.statusCode == 200){
    return jsonDecode(res.body);
  }

  return [];
}