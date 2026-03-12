import 'dart:convert';
import 'package:http/http.dart' as http;

class FollowService {

  static const baseUrl = "http://127.0.0.1:5000/api/follow";

  static Future followUser(String userId,String targetId) async{

    await http.put(
      Uri.parse("$baseUrl/follow/$targetId"),
      headers: {"Content-Type":"application/json"},
      body: jsonEncode({
        "userId":userId
      }),
    );

  }

  static Future unfollowUser(String userId,String targetId) async{

    await http.put(
      Uri.parse("$baseUrl/unfollow/$targetId"),
      headers: {"Content-Type":"application/json"},
      body: jsonEncode({
        "userId":userId
      }),
    );

  }

  static Future getFollowers(String id) async{

    final res = await http.get(
        Uri.parse("$baseUrl/followers/$id")
    );

    return jsonDecode(res.body);

  }

  static Future getFollowing(String id) async{

    final res = await http.get(
        Uri.parse("$baseUrl/following/$id")
    );

    return jsonDecode(res.body);

  }

}