import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class BookmarkService {

  static const baseUrl = "http://127.0.0.1:5000/api/bookmarks";


  // SAVE POST
  static Future savePost(String postId) async {

    final user = await AuthService.getStoredUser();

    final res = await http.post(
      Uri.parse("$baseUrl/save"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "userId": user["_id"],
        "postId": postId
      }),
    );

    return jsonDecode(res.body);
  }


  // GET SAVED POSTS
  static Future getSavedPosts() async {

    final user = await AuthService.getStoredUser();

    final res = await http.get(
      Uri.parse("$baseUrl/${user["_id"]}"),
    );

    return jsonDecode(res.body);
  }
}