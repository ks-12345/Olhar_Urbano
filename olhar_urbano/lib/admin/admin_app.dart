import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../screens/indicators/indicators_page.dart';
import '../services/institutional_panel_service.dart';
import '../services/occurrence_moderation_service.dart';
import '../services/public_indicators_service.dart';
import '../theme/app_colors.dart';
import '../utils/firestore_collections.dart';
import 'admin_dashboard_page.dart';
import 'catalog_management_page.dart';
import 'occurrence_management_page.dart';
import 'reports_management_page.dart';

class AdminApp extends StatelessWidget {
  const AdminApp({
    super.key,
    required this.firebaseAuth,
    required this.firestore,
  });

  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Olhar Urbano — Painel institucional',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      focusColor: AppColors.orange.withValues(alpha: .32),
      hoverColor: AppColors.orange.withValues(alpha: .14),
      inputDecorationTheme: InputDecorationTheme(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.orangeDark, width: 2)),
      ),
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.orange, primary: AppColors.primary, secondary: AppColors.orange),
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: AppTypography.body,
      textTheme: const TextTheme(
        displayLarge: TextStyle(fontFamily: AppTypography.display, color: AppColors.primary),
        displayMedium: TextStyle(fontFamily: AppTypography.display, color: AppColors.primary),
        headlineLarge: TextStyle(fontFamily: AppTypography.display, color: AppColors.primary),
        headlineMedium: TextStyle(fontFamily: AppTypography.display, color: AppColors.primary),
        titleLarge: TextStyle(fontFamily: AppTypography.display, color: AppColors.primary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(backgroundColor: AppColors.orange, foregroundColor: AppColors.dark, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), textStyle: const TextStyle(fontFamily: AppTypography.display, fontSize: 18))),
      appBarTheme: const AppBarTheme(backgroundColor: AppColors.background, foregroundColor: AppColors.primary, elevation: 0),
      cardTheme: CardThemeData(color: Colors.white, elevation: 1, shadowColor: AppColors.primary.withValues(alpha: .1), shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(18)), side: BorderSide(color: AppColors.lightBlue))),
    ),
    home: AdminAccessGate(firebaseAuth: firebaseAuth, firestore: firestore),
  );
}

class AdminAccessGate extends StatefulWidget {
  const AdminAccessGate({
    super.key,
    required this.firebaseAuth,
    required this.firestore,
  });

  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;

  @override
  State<AdminAccessGate> createState() => _AdminAccessGateState();
}

class _AdminAccessGateState extends State<AdminAccessGate> {
  int _retrySeed = 0;

  void _retry() => setState(() => _retrySeed++);

  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
    stream: widget.firebaseAuth.authStateChanges(),
    builder: (context, authSnapshot) {
      if (authSnapshot.hasError) {
        debugPrint('Falha ao verificar a sessão institucional: ${authSnapshot.error}');
        return _GateMessage(
          message: 'Não foi possível verificar a sessão.',
          onRetry: _retry,
        );
      }
      if (authSnapshot.connectionState == ConnectionState.waiting) {
        return const _GateLoading();
      }
      final user = authSnapshot.data;
      if (user == null) {
        return AdminLoginPage(firebaseAuth: widget.firebaseAuth);
      }
      return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        key: ValueKey('${user.uid}-$_retrySeed'),
        future: widget.firestore
            .collection(FirestoreCollections.users)
            .doc(user.uid)
            .get(),
        builder: (context, profileSnapshot) {
          if (profileSnapshot.hasError) {
            debugPrint(
              'Falha ao verificar o perfil institucional: '
              '${profileSnapshot.error}',
            );
            return _GateMessage(
              message: 'Não foi possível verificar seu perfil. Tente novamente.',
              onRetry: _retry,
            );
          }
          if (profileSnapshot.connectionState == ConnectionState.waiting) {
            return const _GateLoading();
          }
          final role = profileSnapshot.data?.data()?['role'];
          if (role is! String || (role != 'manager' && role != 'admin')) {
            return _RestrictedAccessPage(firebaseAuth: widget.firebaseAuth);
          }
          return AdminHomePage(
            firebaseAuth: widget.firebaseAuth,
            firestore: widget.firestore,
            role: role,
            userId: user.uid,
          );
        },
      );
    },
  );
}

class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key, required this.firebaseAuth});

  final FirebaseAuth firebaseAuth;

  @override
  State<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _sending = true);
    try {
      await widget.firebaseAuth.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
    } catch (error, stackTrace) {
      debugPrint('Falha no login do painel: $error\n$stackTrace');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível entrar. Verifique os dados e tente novamente.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Card(
          margin: const EdgeInsets.all(24),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.admin_panel_settings_outlined, size: 44),
                  const SizedBox(height: 12),
                  Text(
                    'Painel institucional',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    key: const ValueKey('admin-email'),
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.username],
                    decoration: const InputDecoration(labelText: 'E-mail'),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Informe seu e-mail.'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const ValueKey('admin-password'),
                    controller: _passwordController,
                    obscureText: true,
                    autofillHints: const [AutofillHints.password],
                    decoration: const InputDecoration(labelText: 'Senha'),
                    validator: (value) => value == null || value.isEmpty
                        ? 'Informe sua senha.'
                        : null,
                    onFieldSubmitted: (_) => _sending ? null : _login(),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _sending ? null : _login,
                    child: _sending
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Entrar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({
    super.key,
    required this.firebaseAuth,
    required this.firestore,
    required this.role,
    required this.userId,
  });

  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;
  final String role;
  final String userId;

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  int _selectedIndex = 0;

  Future<void> _signOut() async {
    try {
      await widget.firebaseAuth.signOut();
    } catch (error, stackTrace) {
      debugPrint('Falha ao encerrar sessão institucional: $error\n$stackTrace');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível encerrar a sessão.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final panelService = InstitutionalPanelService(
      firestore: widget.firestore,
    );
    final moderationService = OccurrenceModerationService(
      firestore: widget.firestore,
    );
    final pages = [
      AdminDashboardPage(service: panelService),
      OccurrenceManagementPage(
        panelService: panelService,
        moderationService: moderationService,
        actorId: widget.userId,
      ),
      ReportsManagementPage(
        panelService: panelService,
        moderationService: moderationService,
      ),
      CatalogManagementPage(
        service: panelService,
        actorId: widget.userId,
      ),
      PublicIndicatorsPage(
        service: PublicIndicatorsService(firestore: widget.firestore),
      ),
    ];
    const destinations = [
      _AdminDestination(Icons.dashboard_outlined, 'Visão geral'),
      _AdminDestination(Icons.report_problem_outlined, 'Ocorrências'),
      _AdminDestination(Icons.flag_outlined, 'Denúncias'),
      _AdminDestination(Icons.construction_outlined, 'Obras e interdições'),
      _AdminDestination(Icons.query_stats_outlined, 'Indicadores'),
    ];
    final compact = MediaQuery.sizeOf(context).width < 900;

    return FocusTraversalGroup(
      policy: ReadingOrderTraversalPolicy(),
      child: Scaffold(
      appBar: AppBar(
        title: const Text('Painel institucional'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Center(child: Text('Acesso: ${widget.role}')),
          ),
          IconButton(
            tooltip: 'Sair do painel',
            constraints: const BoxConstraints.tightFor(width: 48, height: 48),
            onPressed: _signOut,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Row(
        children: [
          if (!compact)
            NavigationRail(
              selectedIndex: _selectedIndex,
              labelType: NavigationRailLabelType.all,
              onDestinationSelected: (index) =>
                  setState(() => _selectedIndex = index),
              destinations: [
                for (final destination in destinations)
                  NavigationRailDestination(
                    icon: Icon(destination.icon),
                    label: Text(destination.label),
                  ),
              ],
            ),
          Expanded(
            child: IndexedStack(index: _selectedIndex, children: pages),
          ),
        ],
      ),
      bottomNavigationBar: compact
          ? NavigationBar(
      height: MediaQuery.textScalerOf(context).scale(1) > 1.5 ? 120 : 104,
              selectedIndex: _selectedIndex,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              onDestinationSelected: (index) =>
                  setState(() => _selectedIndex = index),
              destinations: [
                for (final destination in destinations)
                  NavigationDestination(
                    icon: Icon(destination.icon),
                    label: destination.label,
                  ),
              ],
            )
          : null,
      ),
    );
  }
}

class _AdminDestination {
  const _AdminDestination(this.icon, this.label);

  final IconData icon;
  final String label;
}

class _RestrictedAccessPage extends StatelessWidget {
  const _RestrictedAccessPage({required this.firebaseAuth});

  final FirebaseAuth firebaseAuth;

  Future<void> _signOut(BuildContext context) async {
    try {
      await firebaseAuth.signOut();
    } catch (error, stackTrace) {
      debugPrint('Falha ao encerrar sessão sem permissão: $error\n$stackTrace');
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível encerrar a sessão.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 48),
              const SizedBox(height: 12),
              Text(
                'Acesso restrito',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              const Text(
                'Sua conta não possui o papel manager ou admin. '
                'Solicite a liberação à equipe responsável.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: () => _signOut(context),
                icon: const Icon(Icons.logout),
                label: const Text('Sair'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _GateLoading extends StatelessWidget {
  const _GateLoading();

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(child: Semantics(liveRegion: true, label: 'Carregando painel institucional', child: CircularProgressIndicator())),
  );
}

class _GateMessage extends StatelessWidget {
  const _GateMessage({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(liveRegion: true, child: Text(message)),
          const SizedBox(height: 12),
          FilledButton(onPressed: onRetry, child: const Text('Tentar novamente')),
        ],
      ),
    ),
  );
}
