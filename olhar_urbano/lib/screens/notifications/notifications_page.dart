import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../models/notification_model.dart';
import '../../services/notification_service.dart';
import '../../theme/app_colors.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({
    super.key,
    required this.userId,
    required this.service,
  });

  final String userId;
  final NotificationService service;

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _notifications =
      widget.service.notificationsFor(widget.userId);

  Future<void> _markAsRead(String id) async {
    try {
      await widget.service.markAsRead(id);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Não foi possível marcar como lida: $error'),
        ),
      );
    }
  }

  String _relativeTime(DateTime? date) {
    if (date == null) return 'Data indisponível';
    final elapsed = DateTime.now().difference(date);
    if (elapsed.inMinutes < 1) return 'Agora';
    if (elapsed.inHours < 1) return 'Há ${elapsed.inMinutes} min';
    if (elapsed.inDays < 1) return 'Há ${elapsed.inHours} hora${elapsed.inHours == 1 ? '' : 's'}';
    if (elapsed.inDays == 1) return 'Ontem';
    return 'Há ${elapsed.inDays} dias';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notificações')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _notifications,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Semantics(liveRegion: true, child: Text('Não foi possível carregar as notificações.')),
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: Semantics(liveRegion: true, label: 'Carregando notificacoes', child: CircularProgressIndicator()));
          }
          final notifications = snapshot.data?.docs
                  .map(AppNotification.fromDoc)
                  .toList() ??
              const <AppNotification>[];
          if (notifications.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Você ainda não recebeu notificações.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return ListView.separated(
            itemCount: notifications.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final notification = notifications[index];
              return ListTile(
                leading: Icon(notification.lida ? Icons.notifications_none : Icons.check_circle_outline, color: notification.lida ? AppColors.primary : AppColors.secondary),
                title: Text(notification.mensagem),
                subtitle: Text(_relativeTime(notification.criadoEm)),
                trailing: notification.lida
                    ? null
                    : const Text('Não lida'),
                onTap: notification.lida
                    ? null
                    : () => _markAsRead(notification.id),
              );
            },
          );
        },
      ),
    );
  }
}
