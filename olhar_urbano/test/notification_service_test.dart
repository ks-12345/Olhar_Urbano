import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:olhar_urbano/services/notification_service.dart';

void main() {
  test(
    'conta somente notificações não lidas do usuário e marca como lida',
    () async {
      final firestore = FakeFirebaseFirestore();
      await firestore.collection('notifications').doc('mine').set({
        'userId': 'user-1',
        'occurrenceId': 'occ-1',
        'mensagem': 'O status do seu relato foi atualizado.',
        'lida': false,
      });
      await firestore.collection('notifications').doc('read').set({
        'userId': 'user-1',
        'occurrenceId': 'occ-2',
        'mensagem': 'Notificação antiga.',
        'lida': true,
      });
      await firestore.collection('notifications').doc('other').set({
        'userId': 'user-2',
        'occurrenceId': 'occ-3',
        'mensagem': 'Notificação privada.',
        'lida': false,
      });
      final service = NotificationService(firestore: firestore);

      expect(await service.unreadCountFor('user-1').first, 1);
      await service.markAsRead('mine');
      expect(await service.unreadCountFor('user-1').first, 0);
      expect(
        (await service.notificationsFor('user-1').first).docs,
        hasLength(2),
      );
    },
  );
}
