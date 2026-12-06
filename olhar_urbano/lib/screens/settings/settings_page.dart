import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/public_indicators_service.dart';
import '../../services/notification_service.dart';
import '../../services/admin_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/privacy_notice.dart';
import '../../admin/admin_panel_page.dart';
import '../indicators/indicators_page.dart';
import '../notifications/notifications_page.dart';
import '../profile/profile_page.dart';
import '../works/works_page.dart';

class AppAccessibilityPreferences {
  static final textScale = ValueNotifier<double>(1);
  static final highContrast = ValueNotifier<bool>(false);
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    required this.firebaseAuth,
    required this.firestore,
    required this.onLogout,
    this.isActive = true,
  });
  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;
  final VoidCallback onLogout;
  final bool isActive;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> with RestorationMixin {
  final RestorableDouble _scale = RestorableDouble(1);
  final RestorableBool _highContrast = RestorableBool(false);
  late StreamSubscription<User?> _authSubscription;
  bool _isAdmin = false;
  int _adminCheckGeneration = 0;

  @override
  void initState() {
    super.initState();
    _listenForAuthChanges();
    _checkAdmin(widget.firebaseAuth.currentUser);
  }

  @override
  void didUpdateWidget(covariant SettingsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.firebaseAuth != widget.firebaseAuth) {
      unawaited(_authSubscription.cancel());
      _listenForAuthChanges();
      _checkAdmin(widget.firebaseAuth.currentUser);
    } else if (!oldWidget.isActive && widget.isActive) {
      _checkAdmin(widget.firebaseAuth.currentUser);
    }
  }

  void _listenForAuthChanges() {
    _authSubscription = widget.firebaseAuth.authStateChanges().listen(
      _checkAdmin,
      onError: _onAuthError,
    );
  }

  void _checkAdmin(User? user) {
    final generation = ++_adminCheckGeneration;
    if (!mounted) return;
    setState(() => _isAdmin = false);
    if (user == null) return;
    unawaited(_loadAdminStatus(user, generation));
  }

  Future<void> _loadAdminStatus(User user, int generation) async {
    try {
      final isAdmin = await AdminService(
        firebaseAuth: widget.firebaseAuth,
        firestore: widget.firestore,
      ).isAdmin(user);
      if (!mounted || generation != _adminCheckGeneration) return;
      setState(() => _isAdmin = isAdmin);
    } catch (error, stackTrace) {
      debugPrint(
        'Falha ao verificar acesso administrativo: $error\n$stackTrace',
      );
      if (!mounted || generation != _adminCheckGeneration) return;
      setState(() => _isAdmin = false);
    }
  }

  void _onAuthError(Object error) {
    debugPrint('Falha ao observar alterações de autenticação: $error');
    if (!mounted) return;
    ++_adminCheckGeneration;
    setState(() => _isAdmin = false);
  }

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
    unawaited(_authSubscription.cancel());
    _scale.dispose();
    _highContrast.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _buildSettings(context, isAdmin: _isAdmin);

  Widget _buildSettings(
    BuildContext context, {
    required bool isAdmin,
  }) => SafeArea(
    child: ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      children: [
        Text(
          'Configurações',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 16),
        _item(Icons.person_outline, 'Meu perfil', 'Nome e e-mail da conta', () {
          final user = widget.firebaseAuth.currentUser;
          if (user == null) {
            _mostrarMensagem('Entre na sua conta para acessar o perfil.');
            return;
          }
          _open(
            ProfilePage(
              firebaseAuth: widget.firebaseAuth,
              firestore: widget.firestore,
              onLogout: () {
                Navigator.of(context).pop();
                widget.onLogout();
              },
            ),
            title: 'Meu perfil',
          );
        }),
        _item(
          Icons.notifications_none,
          'Notificações',
          'Atualizações das suas ocorrências',
          () {
            final user = widget.firebaseAuth.currentUser;
            if (user == null) {
              _mostrarMensagem('Entre na sua conta para ver as notificações.');
              return;
            }
            _openRaw(
              NotificationsPage(
                userId: user.uid,
                service: NotificationService(firestore: widget.firestore),
              ),
            );
          },
        ),
        _item(
          Icons.construction_outlined,
          'Obras e interdições',
          'Acompanhe intervenções na cidade',
          () => _open(
            WorksPage(firestore: widget.firestore),
            title: 'Obras e interdições',
          ),
        ),
        _item(
          Icons.query_stats_outlined,
          'Indicadores',
          'Dados públicos da cidade',
          () => _open(
            PublicIndicatorsPage(
              service: PublicIndicatorsService(firestore: widget.firestore),
            ),
            title: 'Indicadores',
          ),
        ),
        if (isAdmin)
          _item(
            Icons.admin_panel_settings_outlined,
            'Painel de administração',
            'Gerenciar ocorrências e usuários',
            () {
              final user = widget.firebaseAuth.currentUser;
              if (user == null) {
                _mostrarMensagem('Entre na sua conta para acessar o painel.');
                return;
              }
              _open(
                AdminPanelPage(
                  service: AdminService(
                    firebaseAuth: widget.firebaseAuth,
                    firestore: widget.firestore,
                  ),
                  admin: user,
                ),
                title: 'Painel de administração',
              );
            },
          ),
        _item(
          Icons.privacy_tip_outlined,
          'Privacidade e segurança',
          'Aviso de uso de dados',
          () => showPrivacyNotice(context),
        ),
        _item(
          Icons.info_outline,
          'Sobre o Olhar Urbano',
          'A cidade pelos olhos de quem vive nela',
          () => showAboutDialog(
            context: context,
            applicationName: 'Olhar Urbano',
            applicationVersion: '1.0.0',
            children: const [
              Text(
                'Uma plataforma comunitária para acompanhar ocorrências, obras e pontos positivos em Limeira - SP.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Acessibilidade',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Expanded(child: Text('Tamanho do texto')),
                    Text('${(_scale.value * 100).round()}%'),
                  ],
                ),
                Slider(
                  value: _scale.value,
                  min: 1,
                  max: 2,
                  divisions: 4,
                  label: '${(_scale.value * 100).round()}%',
                  onChanged: (value) => setState(() {
                    _scale.value = value;
                    AppAccessibilityPreferences.textScale.value = value;
                  }),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Alto contraste'),
                  value: _highContrast.value,
                  onChanged: (value) => setState(() {
                    _highContrast.value = value;
                    AppAccessibilityPreferences.highContrast.value = value;
                  }),
                ),
                const Text(
                  'Preferências guardadas pelo estado de restauração do app.',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        _item(Icons.logout, 'Sair da conta', 'Encerrar esta sessão', _sair),
      ],
    ),
  );

  void _open(Widget page, {String? title}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: title == null ? null : Text(title)),
          body: page,
        ),
      ),
    );
  }

  void _openRaw(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  void _mostrarMensagem(String mensagem) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensagem)));
  }

  Future<void> _sair() async {
    if (widget.firebaseAuth.currentUser == null) {
      _mostrarMensagem('Nenhuma conta está conectada.');
      return;
    }
    try {
      await widget.firebaseAuth.signOut();
      if (!mounted) return;
      widget.onLogout();
    } catch (_) {
      if (!mounted) return;
      _mostrarMensagem('Não foi possível sair da conta. Tente novamente.');
    }
  }

  Widget _item(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) => Card(
    child: ListTile(
      minLeadingWidth: 48,
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );
}
