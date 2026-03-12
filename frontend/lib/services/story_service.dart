import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class StoryService {

  static const baseUrl = "http://127.0.0.1:5000/api/stories";

  /// GET STORIES
  static Future<List> getStories() async {

    final res = await http.get(Uri.parse(baseUrl));

    if(res.statusCode == 200){
      return jsonDecode(res.body);
    }

    return [];
  }

  /// CREATE STORY
  static Future createStory(XFile image, String userId) async {

    var request = http.MultipartRequest(
      "POST",
      Uri.parse("$baseUrl/create"),
    );

    request.fields["userId"] = userId;

    final bytes = await image.readAsBytes();

    request.files.add(
      http.MultipartFile.fromBytes(
        "image",
        bytes,
        filename: image.name,
      ),
    );

    await request.send();
  }

  /// DELETE STORY
  static Future deleteStory(String id) async {

    await http.delete(
      Uri.parse("$baseUrl/delete/$id"),
    );

  }

}