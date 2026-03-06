import 'dart:convert';
import 'package:http/http.dart' as http;

class FollowService {

  static const baseUrl =
      "http://127.0.0.1:5000/api/users";

  static Future sendFollowRequest(
      String targetUserId, String userId) async {

    await http.put(
      Uri.parse("$baseUrl/follow-request/$targetUserId"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"userId": userId}),
    );
  }

  static Future acceptFollowRequest(
      String targetUserId, String userId) async {

    await http.put(
      Uri.parse("$baseUrl/accept-follow/$targetUserId"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"userId": userId}),
    );
  }
}