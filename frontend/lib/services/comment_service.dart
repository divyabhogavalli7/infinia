import 'dart:convert';
import 'package:http/http.dart' as http;

class CommentService {

  static const baseUrl = "http://127.0.0.1:5000/api/comments";

  /// ADD COMMENT
  static Future addComment(
      String postId,
      String userId,
      String text
      ) async {

    await http.post(
      Uri.parse("$baseUrl/add"),
      headers: {"Content-Type":"application/json"},
      body: jsonEncode({
        "postId":postId,
        "userId":userId,
        "text":text
      }),
    );

  }

  /// GET COMMENTS
  static Future<List> getComments(String postId) async{

    final res = await http.get(
      Uri.parse("$baseUrl/$postId"),
    );

    if(res.statusCode==200){
      return jsonDecode(res.body);
    }

    return [];

  }

}