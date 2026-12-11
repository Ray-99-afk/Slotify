import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../services/notification_service.dart';

class NotificationsScreen extends StatelessWidget {
  final String role; // 'Customer' or 'Shopkeeper'

  const NotificationsScreen({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    // Mark all as read when opening the screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<NotificationService>(
        context,
        listen: false,
      ).markAllAsReadForRole(role);
    });

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'Notifications',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.clear_all),
            tooltip: 'Clear All',
            onPressed: () {
              Provider.of<NotificationService>(
                context,
                listen: false,
              ).clearNotificationsForRole(role);
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topLeft,
            radius: 1.5,
            colors: [
              Theme.of(context).colorScheme.surface,
              Theme.of(context).scaffoldBackgroundColor,
            ], // Slate to dark
          ),
        ),
        child: SafeArea(
          child: Consumer<NotificationService>(
            builder: (context, notificationService, child) {
              final notifications = notificationService.getNotificationsForRole(
                role,
              );

              if (notifications.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.notifications_off_outlined,
                        size: 64,
                        color: Theme.of(context).colorScheme.onSurface
                            .withOpacity(0.3),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'No new notifications',
                        style: TextStyle(fontSize: 18),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  final notif = notifications[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.onSurface
                          .withOpacity(notif.isRead ? 0.05 : 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: notif.isRead
                            ? Theme.of(context).colorScheme.onSurface
                                  .withOpacity(0.05)
                            : Theme.of(context).colorScheme.onSurface
                                  .withOpacity(0.1),
                      ),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: notif.isRead
                              ? Colors.white10
                              : const Color(0xFF3B82F6).withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.notifications_active,
                          color: notif.isRead
                              ? Theme.of(context).colorScheme.onSurface
                                    .withOpacity(0.5)
                              : const Color(0xFF3B82F6),
                        ),
                      ),
                      title: Text(
                        notif.title,
                        style: TextStyle(
                          fontWeight: notif.isRead
                              ? FontWeight.normal
                              : FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 8),
                          Text(
                            notif.message,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurface
                                  .withOpacity(0.85),
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            DateFormat('MMM d, h:mm a').format(notif.timestamp),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
