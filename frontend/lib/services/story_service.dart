import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'auth_service.dart';

class StoryService {

  static const String baseUrl =
      "http://127.0.0.1:5000/api/stories";


  // ================= CREATE STORY =================

  static Future createStory(XFile image) async {

    final user = await AuthService.getStoredUser();

    if (user == null) {
      throw Exception("User not logged in");
    }

    var request = http.MultipartRequest(
      "POST",
      Uri.parse("$baseUrl/create"),
    );

    request.fields["userId"] = user["_id"].toString();

    request.files.add(
      await http.MultipartFile.fromPath(
        "image",
        image.path,
      ),
    );

    var response = await request.send();

    var res = await http.Response.fromStream(response);

    return jsonDecode(res.body);
  }


  // ================= GET STORIES =================

  static Future getStories() async {

    final res = await http.get(
      Uri.parse(baseUrl),
    );

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    }

    return [];
  }
}