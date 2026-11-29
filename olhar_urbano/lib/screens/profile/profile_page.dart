import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/occurrence_model.dart';
import '../../services/auth_service.dart';
import '../../theme/app_colors.dart';
import '../../utils/helpers.dart';
import '../auth/auth_screen.dart';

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
  })  : firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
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
  const _PerfilDeslogado({
    required this.firebaseAuth,
    required this.firestore,
  });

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
              const Icon(Icons.account_circle_outlined,
                  size: 70, color: AppColors.primary),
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
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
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
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _stream =
      widget.firestore
          .collection('occurrences')
          .where('userId', isEqualTo: widget.usuario.uid)
          .orderBy('criadoEm', descending: true)
          .snapshots();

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
          final ocorrencias = (snapshot.data?.docs ?? [])
              .map(Occurrence.fromDoc)
              .toList()
            ..sort((a, b) => (b.criadoEm ?? DateTime.now())
                .compareTo(a.criadoEm ?? DateTime.now()));

          final total = ocorrencias.length;
          final abertas = ocorrencias
              .where((o) => grupoStatus(o.status) == 'aberta')
              .length;
          final resolvidas = ocorrencias
              .where((o) => grupoStatus(o.status) == 'resolvida')
              .length;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const SizedBox(height: 8),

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
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (ocorrencias.isEmpty)
                const MensagemCentral(
                  icone: Icons.add_location_alt_outlined,
                  titulo: 'Você ainda não registrou nada',
                  detalhe: 'Use a aba Registrar para reportar '
                      'um problema na sua cidade.',
                )
              else
                ...ocorrencias.map(
                  (o) => _CartaoOcorrencia(ocorrencia: o),
                ),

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

  const _CartaoOcorrencia({
    required this.ocorrencia,
  });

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
                iconeCategoria(ocorrencia.categoryId),
                color: AppColors.primary,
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
                  'Registrada em ${formatarData(ocorrencia.criadoEm)}',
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
