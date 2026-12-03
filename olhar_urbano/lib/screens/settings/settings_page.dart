import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/public_indicators_service.dart';
import '../../services/notification_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/privacy_notice.dart';
import '../indicators/indicators_page.dart';
import '../notifications/notifications_page.dart';
import '../profile/profile_page.dart';
import '../works/works_page.dart';

class AppAccessibilityPreferences {
  static final textScale = ValueNotifier<double>(1);
  static final highContrast = ValueNotifier<bool>(false);
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, required this.firebaseAuth, required this.firestore, required this.onLogout});
  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;
  final VoidCallback onLogout;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> with RestorationMixin {
  final RestorableDouble _scale = RestorableDouble(1);
  final RestorableBool _highContrast = RestorableBool(false);

  @override
  String? get restorationId => 'settings_accessibility';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(_scale, 'text_scale');
    registerForRestoration(_highContrast, 'high_contrast');
    AppAccessibilityPreferences.textScale.value = _scale.value;
    AppAccessibilityPreferences.highContrast.value = _highContrast.value;
  }

  @override
  void dispose() {
    _scale.dispose();
    _highContrast.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(child: ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      children: [
        Text('Configurações', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 16),
        _item(Icons.person_outline, 'Meu perfil', 'Nome e e-mail da conta', () => _open(ProfilePage(firebaseAuth: widget.firebaseAuth, firestore: widget.firestore, onLogout: () => Navigator.of(context).pop()))),
        _item(Icons.notifications_none, 'Notificações', 'Atualizações das suas ocorrências', () {
          final user = widget.firebaseAuth.currentUser;
          if (user != null) _open(NotificationsPage(userId: user.uid, service: NotificationService(firestore: widget.firestore)));
        }),
        _item(Icons.construction_outlined, 'Obras e interdições', 'Acompanhe intervenções na cidade', () => _open(WorksPage(firestore: widget.firestore))),
        _item(Icons.query_stats_outlined, 'Indicadores', 'Dados públicos da cidade', () => _open(PublicIndicatorsPage(service: PublicIndicatorsService(firestore: widget.firestore)))),
        _item(Icons.privacy_tip_outlined, 'Privacidade e segurança', 'Aviso de uso de dados', () => showPrivacyNotice(context)),
        _item(Icons.info_outline, 'Sobre o Olhar Urbano', 'A cidade pelos olhos de quem vive nela', () => showAboutDialog(context: context, applicationName: 'Olhar Urbano', applicationVersion: '1.0.0', children: const [Text('Uma plataforma comunitária para acompanhar ocorrências, obras e pontos positivos em Limeira - SP.') ])),
        const SizedBox(height: 12),
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Acessibilidade', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Row(children: [const Expanded(child: Text('Tamanho do texto')), Text('${(_scale.value * 100).round()}%')]),
          Slider(value: _scale.value, min: 1, max: 2, divisions: 4, label: '${(_scale.value * 100).round()}%', onChanged: (value) => setState(() { _scale.value = value; AppAccessibilityPreferences.textScale.value = value; })),
          SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Alto contraste'), value: _highContrast.value, onChanged: (value) => setState(() { _highContrast.value = value; AppAccessibilityPreferences.highContrast.value = value; })),
          const Text('Preferências guardadas pelo estado de restauração do app.'),
        ]))),
        const SizedBox(height: 8),
        _item(Icons.logout, 'Sair da conta', 'Encerrar esta sessão', () async { await widget.firebaseAuth.signOut(); widget.onLogout(); }),
      ]),
  );

  void _open(Widget page) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  Widget _item(IconData icon, String title, String subtitle, VoidCallback onTap) => Card(
    child: ListTile(minLeadingWidth: 48, leading: Icon(icon, color: AppColors.primary), title: Text(title), subtitle: Text(subtitle), trailing: const Icon(Icons.chevron_right), onTap: onTap),
  );
}
