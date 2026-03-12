import 'dart:convert';
import 'package:http/http.dart' as http;

class NotificationService {

  static Future getNotifications(String userId) async {

    final res = await http.get(
      Uri.parse("http://localhost:5000/api/notifications/$userId")
    );

    return jsonDecode(res.body);

  }

}