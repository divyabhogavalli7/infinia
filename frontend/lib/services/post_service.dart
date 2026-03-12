import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'auth_service.dart';

class PostService {

  static const String baseUrl = "http://127.0.0.1:5000/api/posts";

  /// ================= GET ALL POSTS =================
  static Future<List> getPosts() async {

    final res = await http.get(Uri.parse(baseUrl));

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    }

    return [];
  }

  /// ================= CREATE POST =================
  static Future<bool> createPost(
    XFile image,
    String caption,
    String userId,
  ) async {

    try {

      var request = http.MultipartRequest(
        "POST",
        Uri.parse("$baseUrl/create"),
      );

      request.fields["caption"] = caption;
      request.fields["userId"] = userId;

      final bytes = await image.readAsBytes();

      request.files.add(
        http.MultipartFile.fromBytes(
          "image",
          bytes,
          filename: image.name,
        ),
      );

      var response = await request.send();

      return response.statusCode == 201;

    } catch (e) {

      print("CREATE POST ERROR: $e");
      return false;

    }

  }

  /// ================= LIKE POST =================
  static Future likePost(
    String postId,
    String userId,
  ) async {

    final res = await http.put(
      Uri.parse("$baseUrl/like/$postId"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"userId": userId}),
    );

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    }

    return null;
  }

  /// ================= DELETE POST =================
  static Future deletePost(String id) async {

    await http.delete(
      Uri.parse("$baseUrl/$id"),
    );

  }

  /// ================= GET SAVED POSTS =================
  static Future<List> getSavedPosts() async {

    final user = await AuthService.getStoredUser();

    if (user == null) return [];

    final res = await http.get(
      Uri.parse("$baseUrl/saved/${user["_id"]}"),
    );

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    }

    return [];
  }

  /// ================= GET USER POSTS =================
  static Future<List> getUserPosts(String userId) async {

    final res = await http.get(
      Uri.parse("$baseUrl/user/$userId"),
    );

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    }

    return [];
  }

  /// ================= BOOKMARK POST =================
static Future bookmarkPost(String postId) async {

  final user = await AuthService.getStoredUser();

  if (user == null) {
    print("User not found");
    return null;
  }

  final res = await http.post(
    Uri.parse("$baseUrl/bookmark/$postId"),
    headers: {
      "Content-Type": "application/json"
    },
    body: jsonEncode({
      "userId": user["_id"]
    }),
  );

  print("Bookmark response: ${res.body}");

  if (res.statusCode == 200) {
    return jsonDecode(res.body);
  }

  return null;
}

  /// ================= COMMENT POST =================
  static Future commentPost(String postId, String text) async {

    final user = await AuthService.getStoredUser();
    if (user == null) return null;

    final res = await http.post(
      Uri.parse("$baseUrl/comment/$postId"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "userId": user["_id"],
        "text": text
      }),
    );

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    }

    return null;
  }

}