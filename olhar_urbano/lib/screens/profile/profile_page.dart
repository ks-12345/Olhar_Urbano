import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/occurrence_model.dart';
import '../../services/auth_service.dart';
import '../../services/notification_service.dart';
import '../../theme/app_colors.dart';
import '../../utils/helpers.dart';
import '../../utils/occurrence_filters.dart';
import '../../utils/firestore_collections.dart';
import '../auth/auth_screen.dart';
import '../notifications/notifications_page.dart';

// PERFIL (atualiza sozinho quando o usuário entra ou sai)
class ProfilePage extends StatelessWidget {
  final VoidCallback onLogout;
  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;

  ProfilePage({
    super.key,
    required this.onLogout,
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  }) : firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
       firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: firebaseAuth.authStateChanges(),
      builder: (context, snapshot) {
        final usuario = snapshot.data;

        if (usuario == null) {
          return _PerfilDeslogado(
            firebaseAuth: firebaseAuth,
            firestore: firestore,
          );
        }

        // key: recria o estado se trocar de usuário
        return _PerfilLogado(
          key: ValueKey(usuario.uid),
          usuario: usuario,
          onLogout: onLogout,
          firebaseAuth: firebaseAuth,
          firestore: firestore,
        );
      },
    );
  }
}

class _PerfilDeslogado extends StatelessWidget {
  const _PerfilDeslogado({required this.firebaseAuth, required this.firestore});

  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.account_circle_outlined,
                size: 70,
                color: AppColors.primary,
              ),
              const SizedBox(height: 18),
              const Text(
                'Meu perfil',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: AppColors.dark,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Entre na sua conta para ver seus dados e acompanhar '
                'as ocorrências que você registrou.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.text, height: 1.4),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AuthScreen(
                      authService: AuthService(
                        firebaseAuth: firebaseAuth,
                        firestore: firestore,
                      ),
                    ),
                  ),
                ),
                icon: const Icon(Icons.login),
                label: const Text('Entrar ou criar conta'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.orange,
                  foregroundColor: AppColors.dark,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PerfilLogado extends StatefulWidget {
  final User usuario;
  final VoidCallback onLogout;
  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;

  const _PerfilLogado({
    super.key,
    required this.usuario,
    required this.onLogout,
    required this.firebaseAuth,
    required this.firestore,
  });

  @override
  State<_PerfilLogado> createState() => _PerfilLogadoState();
}

class _PerfilLogadoState extends State<_PerfilLogado> {
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _stream = widget
      .firestore
      .collection(FirestoreCollections.occurrences)
      .where('userId', isEqualTo: widget.usuario.uid)
      .where('visivel', isEqualTo: true)
      .orderBy('criadoEm', descending: true)
      .limit(500)
      .snapshots();

  final TextEditingController _bairroFiltroController = TextEditingController();
  late final NotificationService _notificationService = NotificationService(
    firestore: widget.firestore,
  );
  String? _filtroCategoria;
  String? _filtroStatus;
  PeriodFilter _filtroPeriodo = PeriodFilter.all;

  static const _categorias = {
    'acessibilidade': 'Acessibilidade',
    'infraestrutura': 'Infraestrutura',
    'seguranca_risco': 'Segurança e risco',
    'pontos_positivos': 'Pontos positivos',
    'obras_interdicoes': 'Obras e interdições',
  };

  static const _status = {
    '@em_analise': 'Em análise',
    '@resolvidas': 'Resolvidas',
  };

  @override
  void dispose() {
    _bairroFiltroController.dispose();
    super.dispose();
  }

  Future<void> _sair() async {
    await widget.firebaseAuth.signOut();
    widget.onLogout();
  }

  @override
  Widget build(BuildContext context) {
    final usuario = widget.usuario;
    final nome = (usuario.displayName?.trim().isNotEmpty ?? false)
        ? usuario.displayName!.trim()
        : 'Cidadão';

    return SafeArea(
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _stream,
        builder: (context, snapshot) {
          final ocorrencias =
              (snapshot.data?.docs ?? []).map(Occurrence.fromDoc).toList()
                ..sort(
                  (a, b) => (b.criadoEm ?? DateTime.now()).compareTo(
                    a.criadoEm ?? DateTime.now(),
                  ),
                );

          final total = ocorrencias.length;
          final abertas = ocorrencias
              .where((o) => grupoStatus(o.status) == 'aberta')
              .length;
          final resolvidas = ocorrencias
              .where((o) => grupoStatus(o.status) == 'resolvida')
              .length;
          final filtros = OccurrenceFilters(
            categoryId: _filtroCategoria,
            bairro: _bairroFiltroController.text,
            period: _filtroPeriodo,
          );
          final filtradas = filtros.apply(ocorrencias).where((occurrence) {
            if (_filtroStatus == '@em_analise') return occurrence.status == 'em_analise';
            if (_filtroStatus == '@resolvidas') return grupoStatus(occurrence.status) == 'resolvida';
            return true;
          }).toList();

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: StreamBuilder<int>(
                  stream: _notificationService.unreadCountFor(usuario.uid),
                  builder: (context, countSnapshot) {
                    final count = countSnapshot.data ?? 0;
                    return TextButton.icon(
                      onPressed: () => Navigator.push<void>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => NotificationsPage(
                            userId: usuario.uid,
                            service: _notificationService,
                          ),
                        ),
                      ),
                      icon: Tooltip(
                        message: countSnapshot.hasError
                            ? 'Não foi possível carregar o contador.'
                            : 'Notificações não lidas: $count',
                        child: Badge(
                          isLabelVisible: !countSnapshot.hasError && count > 0,
                          label: Text('$count'),
                          child: const Icon(Icons.notifications_outlined),
                        ),
                      ),
                      label: const Text('Notificações'),
                    );
                  },
                ),
              ),

              // CARTÃO DO USUÁRIO
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.secondary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.white,
                          child: Text(
                            nome[0].toUpperCase(),
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                nome,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                usuario.email ?? '',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        _Numero(valor: total, rotulo: 'Registradas'),
                        _Numero(valor: abertas, rotulo: 'Abertas'),
                        _Numero(valor: resolvidas, rotulo: 'Resolvidas'),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 26),
              const Text(
                'Minhas ocorrências',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: AppColors.dark,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Mostrando até 500 registros visíveis mais recentes.',
                style: TextStyle(fontSize: 12, color: AppColors.text),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _filtroCategoria,
                decoration: const InputDecoration(
                  labelText: 'Filtrar por categoria',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: [
                  const DropdownMenuItem(value: null, child: Text('Todas')),
                  for (final entry in _categorias.entries)
                    DropdownMenuItem(
                      value: entry.key,
                      child: Text(entry.value),
                    ),
                ],
                onChanged: (value) => setState(() => _filtroCategoria = value),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SegmentedButton<String?>(
                  segments: const [
                    ButtonSegment(value: null, label: Text('Todas')),
                    ButtonSegment(value: '@em_analise', label: Text('Em análise')),
                    ButtonSegment(value: '@resolvidas', label: Text('Resolvidas')),
                  ],
                  selected: {_filtroStatus},
                  onSelectionChanged: (selection) => setState(() => _filtroStatus = selection.first),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _bairroFiltroController,
                decoration: const InputDecoration(
                  labelText: 'Filtrar por bairro',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<PeriodFilter>(
                isExpanded: true,
                initialValue: _filtroPeriodo,
                decoration: const InputDecoration(
                  labelText: 'Período',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: const [
                  DropdownMenuItem(
                    value: PeriodFilter.last7Days,
                    child: Text('Últimos 7 dias'),
                  ),
                  DropdownMenuItem(
                    value: PeriodFilter.last30Days,
                    child: Text('Últimos 30 dias'),
                  ),
                  DropdownMenuItem(
                    value: PeriodFilter.all,
                    child: Text('Todo o período'),
                  ),
                ],
                onChanged: (value) =>
                    setState(() => _filtroPeriodo = value ?? PeriodFilter.all),
              ),
              if (filtros.isActive || _filtroStatus != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Filtros ativos: '
                  '${_filtroCategoria == null ? '' : '${_categorias[_filtroCategoria]} · '}'
                  '${_filtroStatus == null ? '' : '${_status[_filtroStatus]} · '}'
                  '${_bairroFiltroController.text.trim().isEmpty ? '' : 'Bairro: ${_bairroFiltroController.text.trim()} · '}'
                  '${_filtroPeriodo == PeriodFilter.last7Days
                      ? 'Últimos 7 dias'
                      : _filtroPeriodo == PeriodFilter.last30Days
                      ? 'Últimos 30 dias'
                      : ''}',
                  style: const TextStyle(fontSize: 12, color: AppColors.text),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => setState(() {
                      _filtroCategoria = null;
                      _filtroStatus = null;
                      _filtroPeriodo = PeriodFilter.all;
                      _bairroFiltroController.clear();
                    }),
                    child: const Text('Limpar filtros'),
                  ),
                ),
              ],
              const SizedBox(height: 12),

              if (snapshot.hasError)
                const MensagemCentral(
                  icone: Icons.cloud_off,
                  titulo: 'Não foi possível carregar suas ocorrências',
                  detalhe: 'Verifique sua conexão e as regras do Firestore.',
                )
              else if (snapshot.connectionState == ConnectionState.waiting &&
                  !snapshot.hasData)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(child: Semantics(liveRegion: true, label: 'Carregando suas ocorrencias', child: CircularProgressIndicator())),
                )
              else if (ocorrencias.isEmpty)
                const MensagemCentral(
                  icone: Icons.add_location_alt_outlined,
                  titulo: 'Você ainda não registrou nada',
                  detalhe:
                      'Use a aba Registrar para reportar '
                      'um problema na sua cidade.',
                )
              else if (filtradas.isEmpty)
                const MensagemCentral(
                  icone: Icons.filter_alt_off_outlined,
                  titulo: 'Nenhuma ocorrência encontrada com esses filtros',
                  detalhe: 'Altere os filtros ou limpe a seleção atual.',
                )
              else
                ...filtradas.map((o) => _CartaoOcorrencia(ocorrencia: o)),

              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: _sair,
                icon: const Icon(Icons.logout),
                label: const Text('Sair da conta'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
              const SizedBox(height: 10),
            ],
          );
        },
      ),
    );
  }
}

class _Numero extends StatelessWidget {
  final int valor;
  final String rotulo;

  const _Numero({required this.valor, required this.rotulo});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            '$valor',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            rotulo,
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _CartaoOcorrencia extends StatelessWidget {
  final Occurrence ocorrencia;

  const _CartaoOcorrencia({required this.ocorrencia});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(16, 14, 6, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                ocorrencia.isPositive
                    ? Icons.thumb_up_alt_outlined
                    : iconeCategoria(ocorrencia.categoryId),
                color: ocorrencia.isPositive
                    ? const Color(0xFF2E8B57)
                    : AppColors.primary,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  ocorrencia.categoryName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.dark,
                  ),
                ),
              ),
              StatusChip(status: ocorrencia.status),
            ],
          ),
          if (ocorrencia.isPositive)
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                'Ponto positivo',
                style: TextStyle(
                  color: Color(0xFF2E8B57),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 6),
                Text(
                  ocorrencia.descricao,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.text,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${ocorrencia.bairro}\n'
                  'Registrada em ${formatarData(ocorrencia.criadoEm)}'
                  '${ocorrencia.impacto == null ? '' : '\nImpacto: '
                      '${rotuloImpacto(ocorrencia.impacto!)}'}'
                  '\nApoios: ${ocorrencia.apoiosCount}',
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
