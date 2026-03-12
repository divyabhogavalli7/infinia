import 'package:flutter/material.dart';
import '../services/notification_service.dart';

class NotificationsScreen extends StatefulWidget {
  final String userId;

  const NotificationsScreen({super.key, required this.userId});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {

  List notifications = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadNotifications();
  }

  void loadNotifications() async {

    final data = await NotificationService.getNotifications(widget.userId);

    setState(() {
      notifications = data;
      loading = false;
    });

  }

  @override
  Widget build(BuildContext context) {

    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView.builder(
      itemCount: notifications.length,
      itemBuilder: (context, index) {

        final n = notifications[index];

        return ListTile(
          leading: CircleAvatar(
            backgroundImage: NetworkImage(
              "http://localhost:5000${n['fromUser']['profileImage']}"
            ),
          ),
          title: Text(
            "${n['fromUser']['username']} ${n['type']} your post"
          ),
        );

      },
    );

  }

}