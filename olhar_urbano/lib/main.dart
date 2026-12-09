import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'services/address_search_service.dart';

import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'services/cloudinary_service.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/map/map_page.dart';
import 'screens/profile/profile_page.dart';
import 'screens/works/works_page.dart';
import 'screens/notifications/notifications_page.dart';
import 'services/notification_service.dart';
import 'services/occurrence_service.dart';
import 'theme/app_colors.dart';
import 'widgets/app_logo.dart';
import 'widgets/app_mascot.dart';
import 'screens/settings/settings_page.dart';
import 'utils/firestore_collections.dart';
import 'utils/helpers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    runApp(OlharUrbanoApp());
  } catch (e) {
    runApp(FirebaseErrorApp(error: e.toString()));
  }
}

// CHAVE DA GOOGLE PLACES API
// Cole aqui a sua chave. Se ficar vazia, o app usa o Photon (gratuito).
const String googlePlacesApiKey = '';

// CHAVE DO GEOAPIFY (gratuita, sem cartão): https://myprojects.geoapify.com
// Usada apenas se a chave do Google acima estiver vazia.
const String geoapifyApiKey = '';

// APLICATIVO PRINCIPAL
class OlharUrbanoApp extends StatelessWidget {
  OlharUrbanoApp({
    super.key,
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
       _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  @override
  Widget build(BuildContext context) {
    final appTheme = ThemeData(
        useMaterial3: true,
        materialTapTargetSize: MaterialTapTargetSize.padded,
        focusColor: AppColors.orange.withValues(alpha: .32),
        hoverColor: AppColors.orange.withValues(alpha: .14),
        inputDecorationTheme: InputDecorationTheme(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primary),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.orangeDark, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.redText, width: 2),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.redText, width: 2),
          ),
        ),
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.orange,
          primary: AppColors.primary,
          secondary: AppColors.orange,
          surface: Colors.white,
        ),
        fontFamily: AppTypography.body,
        textTheme: const TextTheme(
          displayLarge: TextStyle(fontFamily: AppTypography.display, color: AppColors.primary),
          displayMedium: TextStyle(fontFamily: AppTypography.display, color: AppColors.primary),
          displaySmall: TextStyle(fontFamily: AppTypography.display, color: AppColors.primary),
          headlineLarge: TextStyle(fontFamily: AppTypography.display, color: AppColors.primary),
          headlineMedium: TextStyle(fontFamily: AppTypography.display, color: AppColors.primary),
          headlineSmall: TextStyle(fontFamily: AppTypography.display, color: AppColors.primary),
          titleLarge: TextStyle(fontFamily: AppTypography.display, color: AppColors.primary),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 1,
          shadowColor: AppColors.primary.withValues(alpha: .10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: AppColors.lightBlue),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.orange,
            foregroundColor: AppColors.dark,
            minimumSize: const Size(48, 48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            textStyle: const TextStyle(fontFamily: AppTypography.display, fontSize: 18),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          indicatorColor: AppColors.orange.withValues(alpha: .18),
          iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? AppColors.orangeDark : AppColors.primary,
          )),
          labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
            color: states.contains(WidgetState.selected) ? AppColors.orangeText : AppColors.primary,
            fontSize: 11,
          )),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.dark,
          elevation: 0,
          centerTitle: false,
        ),
      );
    return MaterialApp(
      title: 'Olhar Urbano',
      restorationScopeId: 'olhar_urbano',
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      builder: (context, child) => AnimatedBuilder(
        animation: Listenable.merge([
          AppAccessibilityPreferences.textScale,
          AppAccessibilityPreferences.highContrast,
        ]),
        builder: (context, _) {
          final scale = (MediaQuery.textScalerOf(context).scale(1) *
                  AppAccessibilityPreferences.textScale.value)
              .clamp(1.0, 2.0)
              .toDouble();
          final contrast = AppAccessibilityPreferences.highContrast.value;
          final theme = appTheme.copyWith(
            colorScheme: appTheme.colorScheme.copyWith(
              onSurface: contrast ? Colors.black : AppColors.dark,
              outline: contrast ? Colors.black : AppColors.border,
            ),
            dividerColor: contrast ? Colors.black : AppColors.lightBlue,
            cardTheme: appTheme.cardTheme.copyWith(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(color: contrast ? Colors.black : AppColors.lightBlue, width: contrast ? 2 : 1),
              ),
            ),
          );
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
            child: Theme(data: theme, child: child ?? const SizedBox.shrink()),
          );
        },
      ),
      home: SplashGate(firebaseAuth: _firebaseAuth, firestore: _firestore),
    );
  }
}

class SplashGate extends StatefulWidget {
  const SplashGate({super.key, required this.firebaseAuth, required this.firestore});
  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  Timer? _splashTimer;

  @override
  void initState() {
    super.initState();

    _splashTimer = Timer(const Duration(milliseconds: 1100), () {
      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => MainNavigation(
            firebaseAuth: widget.firebaseAuth,
            firestore: widget.firestore,
          ),
        ),
      );
    });
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    _splashTimer = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppMascot(size: 190),
              const SizedBox(height: 12),
              Text(
                'Olhar Urbano',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 8),
              const Text('A cidade pelos olhos de quem vive nela'),
              const SizedBox(height: 22),
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _LoadingDot(),
                  SizedBox(width: 8),
                  _LoadingDot(),
                  SizedBox(width: 8),
                  _LoadingDot(),
                ],
              ),
            ],
          ),
        ),
      );
}

class _LoadingDot extends StatelessWidget {
  const _LoadingDot();
  @override
  Widget build(BuildContext context) => const SizedBox(width: 8, height: 8, child: DecoratedBox(decoration: BoxDecoration(color: AppColors.orange, shape: BoxShape.circle)));
}

// NAVEGAÇÃO PRINCIPAL
class MainNavigation extends StatefulWidget {
  const MainNavigation({
    super.key,
    required this.firebaseAuth,
    required this.firestore,
  });

  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int selectedIndex = 0;

  // CONTROLA A NAVEGAÇÃO E A AUTENTICAÇÃO
  Future<void> changePage(int index) async {
    // Relatar, avisos e configurações pessoais exigem autenticação.
    if ((index == 2 || index == 3) && widget.firebaseAuth.currentUser == null) {
      final resultado = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (context) => AuthScreen(
            authService: AuthService(
              firebaseAuth: widget.firebaseAuth,
              firestore: widget.firestore,
            ),
          ),
        ),
      );

      if (!mounted || resultado != true) return;
    }

    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(onNavigate: changePage, firebaseAuth: widget.firebaseAuth, firestore: widget.firestore),
      MapPage(firebaseAuth: widget.firebaseAuth, firestore: widget.firestore),
      ReportPage(
        firebaseAuth: widget.firebaseAuth,
        firestore: widget.firestore,
      ),
      NotificationsPage(
        userId: widget.firebaseAuth.currentUser?.uid ?? '',
        service: NotificationService(firestore: widget.firestore),
      ),
      SettingsPage(
        firebaseAuth: widget.firebaseAuth,
        firestore: widget.firestore,
        onLogout: () => setState(() => selectedIndex = 0),
        isActive: selectedIndex == 4,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: selectedIndex, children: pages),
      bottomNavigationBar: StreamBuilder<User?>(
        stream: widget.firebaseAuth.authStateChanges(),
        builder: (context, authSnapshot) {
          final user = authSnapshot.data;
          final notificationCount = user == null
              ? const Stream<int>.empty()
              : NotificationService(firestore: widget.firestore)
                    .unreadCountFor(user.uid);
          return StreamBuilder<int>(
            stream: notificationCount,
            builder: (context, countSnapshot) {
              final badge = countSnapshot.data ?? 0;
              return NavigationBar(
                height: MediaQuery.textScalerOf(context).scale(1) > 1.5 ? 108 : 80,
                selectedIndex: selectedIndex,
                onDestinationSelected: changePage,
                backgroundColor: Colors.white,
                indicatorColor: AppColors.orange.withValues(alpha: 0.20),
                destinations: [
                  NavigationDestination(
                    icon: _navigationAssetIcon('assets/images/nav/inicio_inativo.png'),
                    selectedIcon: _navigationAssetIcon('assets/images/nav/inicio_ativo.png'),
                    label: 'Início',
                  ),
                  NavigationDestination(
                    icon: _navigationAssetIcon('assets/images/nav/mapa_inativo.png'),
                    selectedIcon: _navigationAssetIcon('assets/images/nav/mapa_ativo.png'),
                    label: 'Mapa',
                  ),
                  NavigationDestination(
                    icon: _navigationAssetIcon('assets/images/nav/relatar_inativo.png'),
                    selectedIcon: _navigationAssetIcon('assets/images/nav/relatar_ativo.png'),
                    label: 'Relatar',
                  ),
                  NavigationDestination(
                    icon: _navigationProfileIcon(
                      badge,
                      selected: false,
                      hasError: countSnapshot.hasError,
                    ),
                    selectedIcon: _navigationProfileIcon(
                      badge,
                      selected: true,
                      hasError: countSnapshot.hasError,
                    ),
                    label: 'Avisos',
                  ),
                  NavigationDestination(
                    icon: _navigationAssetIcon('assets/images/nav/config_inativo.png'),
                    selectedIcon: _navigationAssetIcon('assets/images/nav/config_ativo.png'),
                    label: 'Configurações',
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _navigationProfileIcon(
    int count, {
    required bool selected,
    required bool hasError,
  }) {
    final icon = _navigationAssetIcon(
      selected
          ? 'assets/images/nav/avisos_ativo.png'
          : 'assets/images/nav/avisos_inativo.png',
    );
    if (hasError) {
      return Tooltip(
        message: 'Não foi possível carregar o contador de notificações.',
        child: icon,
      );
    }
    return Badge(isLabelVisible: count > 0, label: Text('$count'), child: icon);
  }

  Widget _navigationAssetIcon(String assetPath) {
    return Image.asset(
      assetPath,
      width: 28,
      height: 28,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) =>
          const Icon(Icons.circle_outlined, size: 28),
    );
  }
}

// TELA INICIAL
class HomePage extends StatelessWidget {
  final Future<void> Function(int) onNavigate;
  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;

  const HomePage({super.key, required this.onNavigate, required this.firebaseAuth, required this.firestore});

  @override
  Widget build(BuildContext context) => SafeArea(
    child: ListView(padding: const EdgeInsets.all(20), children: [
      Row(children: [const AppLogo(width: 150, height: 46), const Spacer(), IconButton(tooltip: 'Avisos', onPressed: () => onNavigate(3), icon: const Icon(Icons.notifications_none, color: AppColors.primary))]),
      const SizedBox(height: 18),
      Text('Ol\u00e1, seja bem-vindo!', style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 4),
      const Text('Vamos juntos cuidar da nossa cidade?'),
      const SizedBox(height: 18),
      Card(color: AppColors.lightBlue, child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Limeira - SP', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontFamily: AppTypography.display)),
        const SizedBox(height: 6), const Text('Explore ocorr\u00eancias, obras e interdi\u00e7\u00f5es da cidade.'),
        const SizedBox(height: 10),
        ClipRRect(borderRadius: BorderRadius.circular(14), child: const SizedBox(height: 94, width: double.infinity, child: CustomPaint(painter: _MiniMapPainter()))),
        const SizedBox(height: 12), ElevatedButton.icon(onPressed: () => onNavigate(1), icon: const Icon(Icons.map_outlined), label: const Text('Ver Mapa')),
      ]))),
      const SizedBox(height: 18),
      Text('Acessos r\u00e1pidos', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 8),
      GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 2, childAspectRatio: 1.4, crossAxisSpacing: 10, mainAxisSpacing: 10, children: [
        QuickAccessCard(icon: Icons.add_location_alt_outlined, title: 'Relatar ocorr\u00eancia', subtitle: 'Ajude a identificar melhorias', onTap: () => onNavigate(2)),
        QuickAccessCard(icon: Icons.person_pin_circle_outlined, title: 'Minhas ocorr\u00eancias', subtitle: 'Acompanhe seus relatos', onTap: () => _openProfile(context)),
        QuickAccessCard(icon: Icons.volunteer_activism_outlined, title: 'Pontos positivos', subtitle: 'Boas iniciativas locais', onTap: () => onNavigate(1)),
        QuickAccessCard(icon: Icons.history, title: 'Hist\u00f3rico', subtitle: 'Obras e indicadores', onTap: () => _openWorks(context)),
      ]),
      const SizedBox(height: 18),
      Text('Ocorr\u00eancias recentes', style: Theme.of(context).textTheme.titleLarge),
      StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: firestore.collection(FirestoreCollections.occurrences).where('visivel', isEqualTo: true).orderBy('criadoEm', descending: true).limit(5).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Padding(padding: EdgeInsets.all(16), child: Semantics(liveRegion: true, child: Text('N\u00e3o foi poss\u00edvel carregar as ocorr\u00eancias.')));
          if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) return Padding(padding: EdgeInsets.all(20), child: Center(child: Semantics(liveRegion: true, label: 'Carregando ocorr\u00eancias recentes', child: const CircularProgressIndicator())));
          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) return const Padding(padding: EdgeInsets.all(16), child: Text('Ainda n\u00e3o h\u00e1 ocorr\u00eancias p\u00fablicas.'));
          return Column(children: docs.map((doc) {
            final data = doc.data(); final photo = data['photoUrl'] as String?;
            return Card(child: ListTile(
              leading: ClipRRect(borderRadius: BorderRadius.circular(10), child: SizedBox(width: 56, height: 56, child: photo == null ? const ColoredBox(color: AppColors.lightBlue, child: Icon(Icons.location_city)) : Image.network(photo, fit: BoxFit.cover, errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined)))),
              title: Text((data['descricao'] as String? ?? 'Ocorr\u00eancia comunit\u00e1ria').split('\n').first, maxLines: 2, overflow: TextOverflow.ellipsis),
              subtitle: Text('${data['bairro'] ?? 'Limeira'}  \u2022  ${rotuloStatus(data['status'] as String? ?? 'registrada')}'),
            ));
          }).toList());
        },
      ),
    ]),
  );

  void _openProfile(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (routeContext) => Scaffold(
        appBar: AppBar(title: const Text('Meu perfil')),
        body: ProfilePage(
          firebaseAuth: firebaseAuth,
          firestore: firestore,
          onLogout: () => Navigator.of(routeContext).pop(),
        ),
      ),
    ),
  );

  void _openWorks(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Obras e interdições')),
        body: WorksPage(firestore: firestore),
      ),
    ),
  );
}

class _MiniMapPainter extends CustomPainter {
  const _MiniMapPainter();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(AppColors.lightBlue, BlendMode.src);
    final park = Paint()..color = AppColors.secondary.withValues(alpha: .28);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(size.width * .04, size.height * .1, size.width * .22, size.height * .3), const Radius.circular(8)), park);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(size.width * .68, size.height * .58, size.width * .26, size.height * .28), const Radius.circular(8)), park);
    final road = Paint()..color = Colors.white..strokeWidth = 5..style = PaintingStyle.stroke;
    for (final fraction in [.25, .52, .78]) {
      canvas.drawLine(Offset(size.width * fraction, 0), Offset(size.width * (fraction - .12), size.height), road);
      canvas.drawLine(Offset(0, size.height * fraction), Offset(size.width, size.height * (fraction - .08)), road);
    }
    final river = Paint()..color = const Color(0xFF92D8E6)..strokeWidth = 9..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
    final path = Path()..moveTo(size.width * .16, size.height * .90)..cubicTo(size.width * .35, size.height * .60, size.width * .46, size.height * .94, size.width * .64, size.height * .54)..cubicTo(size.width * .76, size.height * .28, size.width * .82, size.height * .40, size.width, size.height * .12);
    canvas.drawPath(path, river);
  }
  @override
  bool shouldRepaint(covariant _MiniMapPainter oldDelegate) => false;
}

// CARD DE ACESSO RÁPIDO
class QuickAccessCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const QuickAccessCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(17),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: AppColors.lightBlue,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.primary, size: 27),
            const SizedBox(height: 9),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: AppTypography.display,
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 10, color: AppColors.text),
            ),
          ],
        ),
      ),
    );
  }
}

// CATEGORIAS
class CategoryChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const CategoryChip({super.key, required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 17, color: AppColors.primary),
      label: Text(label, style: const TextStyle(fontSize: 11)),
      backgroundColor: Colors.white,
      side: BorderSide(color: Colors.grey.withValues(alpha: 0.15)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }
}

// SUGESTÃO DE ENDEREÇO (autocomplete)
class _Sugestao {
  final String titulo;
  final String subtitulo;
  final String enderecoCompleto;
  final String? placeId; // Google: coordenadas buscadas ao escolher
  final String? bairro;
  final bool estabelecimento;
  final double? latitude;
  final double? longitude;
  final String? cidade;
  final String? selo;

  const _Sugestao({
    required this.titulo,
    required this.subtitulo,
    required this.enderecoCompleto,
    this.placeId,
    this.bairro,
    this.estabelecimento = false,
    this.latitude,
    this.longitude,
    this.cidade,
    this.selo,
  });
}

// REGISTRAR OCORRÊNCIA
class ReportPage extends StatefulWidget {
  ReportPage({
    super.key,
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
    CloudinaryService? cloudinaryService,
    OccurrenceService? occurrenceService,
    this.addressGeocoder,
    this.neighborhoodGeocoder,
  }) : firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
       firestore = firestore ?? FirebaseFirestore.instance,
       cloudinaryService = cloudinaryService ?? CloudinaryService(),
       occurrenceService =
           occurrenceService ??
           OccurrenceService(
             firestore: firestore ?? FirebaseFirestore.instance,
           );

  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;
  final CloudinaryService cloudinaryService;
  final OccurrenceService occurrenceService;
  final Future<GeoPoint> Function(String address)? addressGeocoder;
  final Future<String?> Function(double lat, double lng)? neighborhoodGeocoder;

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  // Criado só quando necessário: o plugin geocoding não tem versão web
  // e instanciá-lo na criação da tela causava "Unexpected null value".
  Geocoding get _geocoding => Geocoding();
  final _formKey = GlobalKey<FormState>();
  final _descricaoController = TextEditingController();
  final _enderecoController = TextEditingController();
  final _bairroController = TextEditingController();

  String? _categoria;
  double? _latitude;
  double? _longitude;
  bool _buscandoLocalizacao = false;
  int _revisaoLocalizacao = 0;

  // Autocomplete de endereço
  Timer? _debounce;
  List<_Sugestao> _sugestoes = [];
  bool _buscandoSugestoes = false;
  String _ultimaBusca = '';
  String? _avisoSugestoes; // erro ou "nenhum resultado"
  String _sessionToken = _novoSessionToken();
  final AddressSearchService _addressSearch = PhotonAddressSearchService();
  final Map<String, List<_Sugestao>> _cacheBuscas = {};
  int _requestId = 0;

  static String _novoSessionToken() {
    final r = Random.secure();
    return List.generate(32, (_) => r.nextInt(16).toRadixString(16)).join();
  }

  bool _salvando = false;
  bool _enviandoFoto = false;
  double _progressoUpload = 0;
  Uint8List? _foto;
  String? _impacto;

  final Map<String, String> _categorias = const {
    'acessibilidade': 'Acessibilidade',
    'infraestrutura': 'Infraestrutura',
    'seguranca_risco': 'Segurança e risco',
    'pontos_positivos': 'Pontos positivos',
    'obras_interdicoes': 'Obras e interdições',
  };

  @override
  void dispose() {
    _debounce?.cancel();
    _descricaoController.dispose();
    _enderecoController.dispose();
    _bairroController.dispose();
    super.dispose();
  }

  void _mostrarMensagem(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  // Chamado a cada letra digitada; espera o usuário parar um instante.
  void _aoDigitarEndereco(String texto) {
    _revisaoLocalizacao++;
    ++_requestId;
    _ultimaBusca = texto;
    // Editou o endereço: as coordenadas anteriores deixam de valer.
    if (_latitude != null || _longitude != null) {
      setState(() {
        _latitude = null;
        _longitude = null;
        _bairroController.clear();
      });
    }

    _debounce?.cancel();

    final busca = texto.trim();
    if (widget.addressGeocoder != null) {
      setState(() {
        _avisoSugestoes = null;
        _sugestoes = [];
        _buscandoSugestoes = false;
      });
      return;
    }

    if (busca.length < 3) {
      setState(() {
        _avisoSugestoes = null;
        _sugestoes = [];
        _buscandoSugestoes = false;
      });
      return;
    }

    _debounce = Timer(
      const Duration(milliseconds: 400),
      () => _buscarSugestoes(busca),
    );
  }

  Future<void> _buscarSugestoes(String busca) async {
    final normalizada = PhotonAddressSearchService.normalize(busca);
    if (normalizada.length < 3) return;
    final requestId = ++_requestId;
    _ultimaBusca = busca;
    setState(() {
      _buscandoSugestoes = true;
      _avisoSugestoes = null;
    });

    try {
      final cached = _cacheBuscas[normalizada.toLowerCase()];
      final lista = cached ?? (googlePlacesApiKey.isNotEmpty
          ? await _sugestoesGoogle(normalizada)
          : geoapifyApiKey.isNotEmpty
          ? await _sugestoesGeoapify(normalizada)
          : await _sugestoesPhoton(normalizada));
      _cacheBuscas[normalizada.toLowerCase()] = lista;
      if (_cacheBuscas.length > 20) _cacheBuscas.remove(_cacheBuscas.keys.first);

      // Ignora respostas antigas se o usuário já digitou mais.
      if (!mounted || busca != _ultimaBusca || requestId != _requestId) return;
      setState(() {
        _sugestoes = lista;
        _avisoSugestoes = lista.isEmpty ? 'Nenhuma sugestão encontrada.' : null;
      });
    } catch (error, stackTrace) {
      debugPrint('Erro ao buscar sugestões: $error\n$stackTrace');
      if (mounted && busca == _ultimaBusca && requestId == _requestId) {
        setState(() {
          _sugestoes = [];
          _avisoSugestoes = 'Não foi possível buscar sugestões.';
        });
        _mostrarMensagem(
          'Não foi possível buscar sugestões de endereço. Você pode tentar '
          'novamente ou informar o endereço manualmente.',
        );
      }
    } finally {
      if (mounted && busca == _ultimaBusca && requestId == _requestId) {
        setState(() => _buscandoSugestoes = false);
      }
    }
  }

  // Google Places API (New) - Autocomplete
  Future<List<_Sugestao>> _sugestoesGoogle(String busca) async {
    final resposta = await http
        .post(
          Uri.https('places.googleapis.com', '/v1/places:autocomplete'),
          headers: {
            'Content-Type': 'application/json',
            'X-Goog-Api-Key': googlePlacesApiKey,
          },
          body: jsonEncode({
            'input': busca,
            'languageCode': 'pt-BR',
            'regionCode': 'br',
            'includedRegionCodes': ['br'],
            'sessionToken': _sessionToken,
          }),
        )
        .timeout(const Duration(seconds: 8));

    if (resposta.statusCode != 200) {
      throw Exception('Google Places: ${resposta.statusCode}');
    }

    final dados = jsonDecode(resposta.body) as Map<String, dynamic>;
    final itens = dados['suggestions'] as List<dynamic>? ?? [];

    final lista = <_Sugestao>[];
    for (final item in itens) {
      final previsao = item['placePrediction'] as Map<String, dynamic>?;
      if (previsao == null) continue;

      final textoCompleto = previsao['text']?['text'] as String? ?? '';
      final formato = previsao['structuredFormat'] as Map<String, dynamic>?;
      final principal = formato?['mainText']?['text'] as String?;
      final secundario = formato?['secondaryText']?['text'] as String?;

      lista.add(
        _Sugestao(
          titulo: principal ?? textoCompleto,
          subtitulo: secundario ?? '',
          enderecoCompleto: textoCompleto,
          placeId: previsao['placeId'] as String?,
          estabelecimento:
              (previsao['types'] as List<dynamic>? ?? []).any(
                (type) => const {
                  'establishment',
                  'point_of_interest',
                  'store',
                }.contains(type),
              ),
        ),
      );
    }
    return lista;
  }

  // Google Places API (New) - coordenadas do lugar escolhido
  Future<void> _coordenadasGoogle(_Sugestao sugestao, int revisao) async {
    final uri = Uri.https(
      'places.googleapis.com',
      '/v1/places/${sugestao.placeId}',
      {'sessionToken': _sessionToken},
    );

    final resposta = await http
        .get(
          uri,
          headers: {
            'X-Goog-Api-Key': googlePlacesApiKey,
          'X-Goog-FieldMask': 'location,addressComponents',
          },
        )
        .timeout(const Duration(seconds: 8));

    if (resposta.statusCode != 200) {
      throw Exception('Não foi possível obter a localização do endereço.');
    }

    final dados = jsonDecode(resposta.body) as Map<String, dynamic>;
    final location = dados['location'] as Map<String, dynamic>?;
    if (location == null ||
        location['latitude'] is! num ||
        location['longitude'] is! num) {
      throw Exception('O resultado não possui coordenadas disponíveis.');
    }
    if (revisao == _revisaoLocalizacao) {
      _latitude = (location['latitude'] as num).toDouble();
      _longitude = (location['longitude'] as num).toDouble();
    }
  }

  // Geoapify - plano gratuito, sem cartão
  Future<List<_Sugestao>> _sugestoesGeoapify(String busca) async {
    final uri = Uri.https('api.geoapify.com', '/v1/geocode/autocomplete', {
      'text': busca,
      'lang': 'pt',
      'limit': '5',
      'filter': 'countrycode:br',
      'apiKey': geoapifyApiKey,
    });

    final resposta = await http.get(uri).timeout(const Duration(seconds: 8));
    if (resposta.statusCode != 200) {
      throw Exception('Geoapify: ${resposta.statusCode}');
    }

    final dados = jsonDecode(resposta.body) as Map<String, dynamic>;
    final itens = dados['features'] as List<dynamic>? ?? [];

    final lista = <_Sugestao>[];
    for (final item in itens) {
      final props = item['properties'] as Map<String, dynamic>;

      final linha1 = props['address_line1'] as String? ?? '';
      final linha2 = props['address_line2'] as String? ?? '';
      final formatado = props['formatted'] as String? ?? linha1;

      lista.add(
        _Sugestao(
          titulo: linha1.isEmpty ? formatado : linha1,
          subtitulo: linha2,
          enderecoCompleto: formatado,
          latitude: (props['lat'] as num).toDouble(),
          longitude: (props['lon'] as num).toDouble(),
          bairro: props['suburb'] as String? ??
              props['district'] as String? ??
              props['neighbourhood'] as String?,
          estabelecimento: (props['result_type'] as String? ?? '') == 'amenity' ||
              (props['category'] as String? ?? '').startsWith('commercial'),
        ),
      );
    }
    return lista;
  }

  // Photon (OpenStreetMap) - alternativa gratuita, sem chave
  Future<List<_Sugestao>> _sugestoesPhoton(String busca) async {
    final results = await _addressSearch.search(busca);
    return results.map(_sugestaoDeEndereco).toList();
  }

  _Sugestao _sugestaoDeEndereco(AddressSuggestion item) => _Sugestao(
    titulo: item.name,
    subtitulo: [item.neighborhood, item.city].whereType<String>().where((s) => s.isNotEmpty).join(', '),
    enderecoCompleto: item.address,
    latitude: item.latitude,
    longitude: item.longitude,
    bairro: item.neighborhood,
    cidade: item.city,
    selo: item.badge,
    estabelecimento: !{'street', 'house', 'city', 'district'}.contains(item.kind),
  );

  Future<void> _buscarAlternativaNominatim() async {
    final query = PhotonAddressSearchService.normalize(_enderecoController.text);
    if (query.length < 3) return;
    setState(() {
      _buscandoSugestoes = true;
      _avisoSugestoes = null;
    });
    try {
      final results = await _addressSearch.searchFallback(query);
      if (!mounted || query != PhotonAddressSearchService.normalize(_enderecoController.text)) return;
      setState(() {
        _sugestoes = results.map(_sugestaoDeEndereco).toList();
        _avisoSugestoes = results.isEmpty ? 'Nenhuma sugestão encontrada.' : null;
      });
    } catch (error, stackTrace) {
      debugPrint('Falha na busca alternativa: $error\n$stackTrace');
      if (!mounted) return;
      setState(() {
        _sugestoes = [];
        _avisoSugestoes = 'A busca alternativa também falhou. Marque o ponto no mapa ou informe o endereço manualmente.';
      });
    } finally {
      if (mounted) setState(() => _buscandoSugestoes = false);
    }
  }
  Future<void> _escolherSugestao(_Sugestao sugestao) async {
    _debounce?.cancel();
    FocusScope.of(context).unfocus();

    final revisao = ++_revisaoLocalizacao;
    setState(() {
      _enderecoController.text = sugestao.enderecoCompleto;
      _sugestoes = [];
      _latitude = sugestao.latitude;
      _longitude = sugestao.longitude;
      _bairroController.text = sugestao.bairro?.trim() ?? '';
    });

    // Google: as coordenadas vêm numa segunda chamada.
    if (sugestao.placeId != null) {
      try {
        await _coordenadasGoogle(sugestao, revisao);
        if (mounted && revisao == _revisaoLocalizacao) setState(() {});
      } catch (error, stackTrace) {
        debugPrint(
          'Falha ao obter coordenadas do endereço: $error\n$stackTrace',
        );
        _mostrarMensagem(error.toString().replaceFirst('Exception: ', ''));
      } finally {
        // Encerra a sessão de cobrança do autocomplete.
        _sessionToken = _novoSessionToken();
      }
    }
    if (revisao == _revisaoLocalizacao) {
      await _preencherBairroAutomaticamente(revisao: revisao);
    }
  }

  Future<void> _selecionarPontoNoMapa() async {
    final ponto = await showDialog<LatLng>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Toque no mapa para marcar o local'),
        content: SizedBox(
          width: 520,
          height: 380,
          child: FlutterMap(
            options: MapOptions(
              initialCenter: LatLng(
                _latitude ?? SearchConfig.latitude,
                _longitude ?? SearchConfig.longitude,
              ),
              initialZoom: 13,
              onTap: (_, point) => Navigator.of(dialogContext).pop(point),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.olharurbano.app',
              ),
            ],
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancelar'))],
      ),
    );
    if (ponto == null || !mounted) return;
    setState(() {
      _latitude = ponto.latitude;
      _longitude = ponto.longitude;
      _enderecoController.text = 'Ponto selecionado no mapa';
      _bairroController.clear();
      _sugestoes = [];
      _avisoSugestoes = null;
    });
  }

  Future<void> _usarGPS() async {
    setState(() => _buscandoLocalizacao = true);

    try {
      final servicoAtivo = await Geolocator.isLocationServiceEnabled();
      if (!servicoAtivo) {
        throw Exception('Ative a localização (GPS) do aparelho.');
      }

      LocationPermission permissao = await Geolocator.checkPermission();

      if (permissao == LocationPermission.denied) {
        permissao = await Geolocator.requestPermission();
      }

      if (permissao == LocationPermission.denied ||
          permissao == LocationPermission.deniedForever) {
        throw Exception('Permita o acesso à localização nas configurações.');
      }

      // Com limite de tempo, para nunca ficar esperando para sempre.
      final posicao = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      // O endereço é opcional: se o geocoding falhar, o GPS continua valendo.
      String endereco = 'Localização obtida pelo GPS';

      try {
        if (kIsWeb) throw UnsupportedError('geocoding indisponível na web');

        final enderecos = await _geocoding
            .placemarkFromCoordinates(posicao.latitude, posicao.longitude)
            .timeout(const Duration(seconds: 8));

        if (enderecos.isNotEmpty) {
          final local = enderecos.first;
          final partes = [
            local.street,
            local.subLocality,
            local.locality,
            local.administrativeArea,
          ].whereType<String>().where((parte) => parte.trim().isNotEmpty);

          final enderecoFormatado = partes.join(', ');
          if (enderecoFormatado.isNotEmpty) {
            endereco = enderecoFormatado;
          }
        }
      } catch (_) {
        debugPrint('Não foi possível converter as coordenadas em endereço.');
      }

      if (!mounted) return;

      setState(() {
        _revisaoLocalizacao++;
        _latitude = posicao.latitude;
        _longitude = posicao.longitude;
        _enderecoController.text = endereco;
      });
      final revisao = _revisaoLocalizacao;
      await _preencherBairroAutomaticamente(revisao: revisao);

      _mostrarMensagem('Localização obtida pelo GPS.');
    } catch (e) {
      debugPrint('Falha ao obter localização pelo GPS: $e');
      _mostrarMensagem(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _buscandoLocalizacao = false);
      }
    }
  }

  Future<void> _buscarCoordenadasDoEndereco() async {
    // Se o GPS já preencheu as coordenadas, não precisa buscar de novo.
    if (_latitude != null && _longitude != null) return;

    final endereco = _enderecoController.text.trim();

    if (endereco.isEmpty) {
      throw Exception('Informe o endereço ou use o GPS.');
    }

    final addressGeocoder = widget.addressGeocoder;
    if (addressGeocoder != null) {
      final coordenadas = await addressGeocoder(endereco);
      _latitude = coordenadas.latitude;
      _longitude = coordenadas.longitude;
      return;
    }

    if (kIsWeb) {
      // Na web o plugin geocoding não existe: usa o Nominatim (OpenStreetMap).
      final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
        'q': endereco,
        'format': 'json',
        'limit': '1',
      });
      final resposta = await http.get(uri).timeout(const Duration(seconds: 10));

      if (resposta.statusCode != 200) {
        throw Exception('Falha ao buscar o endereço (${resposta.statusCode}).');
      }

      final lista = jsonDecode(resposta.body) as List<dynamic>;
      if (lista.isEmpty) {
        throw Exception('Não foi possível localizar esse endereço.');
      }

      _latitude = double.parse(lista.first['lat'] as String);
      _longitude = double.parse(lista.first['lon'] as String);
      return;
    }

    final resultados = await _geocoding
        .locationFromAddress(endereco)
        .timeout(const Duration(seconds: 10));

    if (resultados.isEmpty) {
      throw Exception('Não foi possível localizar esse endereço.');
    }

    _latitude = resultados.first.latitude;
    _longitude = resultados.first.longitude;
  }

  Future<String?> _buscarBairro(double lat, double lng) async {
    final injectedGeocoder = widget.neighborhoodGeocoder;
    if (injectedGeocoder != null) {
      return injectedGeocoder(lat, lng);
    }

    final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
      'format': 'jsonv2',
      'lat': '$lat',
      'lon': '$lng',
      'zoom': '18',
      'addressdetails': '1',
    });
    final response = await http.get(uri).timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw Exception(
        'Falha ao identificar o bairro (${response.statusCode}).',
      );
    }

    final result = jsonDecode(response.body);
    if (result is! Map<String, dynamic>) return null;
    final address = result['address'];
    if (address is! Map<String, dynamic>) return null;
    for (final key in const ['suburb', 'neighbourhood', 'city_district']) {
      final value = address[key];
      if (value is String && value.trim().isNotEmpty) return value.trim();
    }
    return null;
  }

  Future<void> _preencherBairroAutomaticamente({int? revisao}) async {
    if (_bairroController.text.trim().isNotEmpty ||
        _latitude == null ||
        _longitude == null) {
      return;
    }

    try {
      final bairro = await _buscarBairro(_latitude!, _longitude!);
      if (!mounted ||
          (revisao != null && revisao != _revisaoLocalizacao) ||
          _bairroController.text.trim().isNotEmpty ||
          bairro == null ||
          bairro.trim().isEmpty) {
        return;
      }
      _bairroController.text = bairro.trim();
      setState(() {});
    } catch (error, stackTrace) {
      debugPrint(
        'Falha ao identificar bairro por coordenadas: $error\n$stackTrace',
      );
    }
  }

  Future<void> _registrarOcorrencia() async {
    if (_categoria == null) {
      _registrarFalha('Selecione uma categoria.');
      return;
    }
    if (_impacto == null) {
      _registrarFalha('Selecione o impacto percebido.');
      return;
    }

    final form = _formKey.currentState;
    if (form == null) {
      _registrarFalha(
        'Não foi possível validar o formulário. Feche e abra esta tela.',
      );
      return;
    }
    if (!form.validate()) {
      _registrarFalha('Revise os campos destacados antes de registrar.');
      return;
    }

    setState(() => _salvando = true);

    try {
      final usuario = widget.firebaseAuth.currentUser;
      if (usuario == null) {
        throw Exception('Faça login para registrar uma ocorrência.');
      }

      await _buscarCoordenadasDoEndereco();
      if (_latitude == null || _longitude == null) {
        throw Exception(
          'Não foi possível obter as coordenadas. Escolha uma sugestão '
          'de endereço ou use o GPS.',
        );
      }
      await _preencherBairroAutomaticamente();
      if (_bairroController.text.trim().isEmpty) {
        throw StateError(
          'Não foi possível identificar o bairro automaticamente. '
          'Informe o bairro manualmente.',
        );
      }

      String? photoUrl;
      final fotoIgnorada =
          _foto != null && !widget.cloudinaryService.configurado;
      if (_foto != null && widget.cloudinaryService.configurado) {
        setState(() {
          _enviandoFoto = true;
          _progressoUpload = 0;
        });
        photoUrl = await widget.cloudinaryService.enviar(
          _foto!,
          onProgress: (progress) {
            if (mounted) setState(() => _progressoUpload = progress);
          },
        );
        if (mounted) setState(() => _enviandoFoto = false);
      }

      await widget.occurrenceService
          .registrar(
            userId: usuario.uid,
            categoryId: _categoria!,
            descricao: _descricaoController.text,
            lat: _latitude!,
            lng: _longitude!,
            bairro: _bairroController.text,
            impacto: _impacto!,
            photoUrl: photoUrl,
          )
          .timeout(const Duration(seconds: 15));

      if (!mounted) return;

      _formKey.currentState!.reset();
      _descricaoController.clear();
      _enderecoController.clear();
      _bairroController.clear();

      setState(() {
        _categoria = null;
        _latitude = null;
        _longitude = null;
        _foto = null;
        _impacto = null;
      });

      _mostrarMensagem(
        fotoIgnorada
            ? 'Ocorrência registrada sem foto porque o Cloudinary não está '
                  'configurado.'
            : 'Ocorrência registrada com sucesso!',
      );
    } catch (error, stackTrace) {
      debugPrint('Falha ao registrar ocorrência: $error\n$stackTrace');
      _mostrarMensagem(_mensagemErroEnvio(error));
    } finally {
      if (mounted) {
        setState(() {
          _salvando = false;
          _enviandoFoto = false;
        });
      }
    }
  }

  void _registrarFalha(String mensagem) {
    debugPrint('Envio de ocorrência interrompido: $mensagem');
    _mostrarMensagem(mensagem);
  }

  String _mensagemErroEnvio(Object error) {
    if (error is FirebaseException) {
      if (error.code == 'permission-denied') {
        return 'O Firestore recusou o registro. Verifique sua conta e as '
            'permissões e tente novamente.';
      }
      if (error.code == 'unavailable' || error.code == 'deadline-exceeded') {
        return 'Não foi possível conectar ao serviço. Verifique sua internet '
            'e tente novamente.';
      }
      return 'Não foi possível salvar a ocorrência no Firestore. Tente '
          'novamente.';
    }
    if (error is TimeoutException) {
      return 'O envio demorou demais. Verifique sua conexão e tente novamente.';
    }
    if (error is StateError) return error.message;
    if (error is ArgumentError) return error.message.toString();
    if (error is Exception) {
      return error.toString().replaceFirst('Exception: ', '');
    }
    return 'Ocorreu um erro inesperado ao registrar. Tente novamente.';
  }

  Future<void> _selecionarFoto(ImageSource source) async {
    if (!widget.cloudinaryService.configurado) {
      debugPrint('Cloudinary não configurado; o relato continuará sem foto.');
      _mostrarMensagem(
        'O envio de fotos ainda não está configurado. Você pode registrar '
        'a ocorrência sem foto.',
      );
      return;
    }
    try {
      final arquivo = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      if (arquivo == null) return;
      final foto = await widget.cloudinaryService.comprimir(
        await arquivo.readAsBytes(),
      );
      if (mounted) setState(() => _foto = foto);
    } on StateError catch (error, stackTrace) {
      debugPrint('Falha ao preparar a foto: $error\n$stackTrace');
      _mostrarMensagem(error.message);
    } catch (error, stackTrace) {
      debugPrint(
        'Falha ao selecionar ou comprimir a foto: $error\n$stackTrace',
      );
      _mostrarMensagem('Não foi possível preparar a foto. Tente novamente.');
    }
  }

  Future<void> _escolherFoto() async {
    try {
      final source = await showModalBottomSheet<ImageSource>(
        context: context,
        builder: (context) => SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Usar câmera'),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Escolher da galeria'),
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
            ],
          ),
        ),
      );
      if (source != null) await _selecionarFoto(source);
    } catch (error, stackTrace) {
      debugPrint('Falha ao abrir opções de foto: $error\n$stackTrace');
      _mostrarMensagem('Não foi possível abrir as opções de foto.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              const Icon(
                Icons.add_location_alt_outlined,
                size: 42,
                color: AppColors.primary,
              ),
              const SizedBox(height: 16),
              Text(
                _categoria == 'pontos_positivos'
                    ? 'Registrar ponto positivo'
                    : 'Relatar ocorrência',
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: AppColors.dark,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Ajude a identificar o que precisa melhorar na nossa cidade.',
                style: TextStyle(color: AppColors.text, height: 1.4),
              ),
              const SizedBox(height: 24),
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(14),
                  child: Text(
                    'Relatos e apoios da comunidade não equivalem a uma '
                    'verificação oficial.',
                    style: TextStyle(color: AppColors.text, height: 1.4),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: _categoria,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'Categoria',
                  border: OutlineInputBorder(),
                ),
                items: _categorias.entries
                    .map(
                      (categoria) => DropdownMenuItem(
                        value: categoria.key,
                        child: Text(categoria.value),
                      ),
                    )
                    .toList(),
                onChanged: (valor) => setState(() => _categoria = valor),
                validator: (valor) =>
                    valor == null ? 'Selecione uma categoria.' : null,
              ),
              const SizedBox(height: 16),
              const Text('Nível de impacto'),
              const SizedBox(height: 6),
              Wrap(spacing: 8, children: [
                for (final option in const [
                  ('baixo', 'Baixo', AppColors.lightBlue),
                  ('medio', 'Médio', AppColors.yellow),
                  ('alto', 'Alto', Color(0xFFF9DAD9)),
                ])
                  Semantics(
                    button: true,
                    selected: _impacto == option.$1,
                    label: 'Impacto ${option.$2}',
                    child: ChoiceChip(
                      label: Text(option.$2, style: const TextStyle(color: AppColors.dark)),
                      selected: _impacto == option.$1,
                      selectedColor: option.$3,
                      avatar: _impacto == option.$1 ? const Icon(Icons.check, size: 18, color: AppColors.dark) : null,
                      onSelected: (selected) => setState(() => _impacto = selected ? option.$1 : null),
                    ),
                  ),
              ]),
              if (_impacto == null)
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Text('Selecione o impacto percebido.', style: TextStyle(color: AppColors.redText, fontSize: 12)),
                ),
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text(
                  'É uma percepção da comunidade e não substitui análise técnica.',
                  style: TextStyle(fontSize: 12, color: AppColors.text),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _descricaoController,
                minLines: 3,
                maxLines: 5,
                decoration: InputDecoration(
                  labelText: _categoria == 'pontos_positivos'
                      ? 'Descrição do ponto positivo'
                      : 'Descrição do problema',
                  hintText: _categoria == 'pontos_positivos'
                      ? 'Descreva o que torna este local positivo...'
                      : 'Descreva o que aconteceu e onde...',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                validator: (valor) {
                  if (valor == null || valor.trim().isEmpty) {
                    return 'Descreva a ocorrência.';
                  }
                  if (valor.trim().length < 10) {
                    return 'Digite pelo menos 10 caracteres.';
                  }
                  if (valor.trim().length > 2000) {
                    return 'A descrição deve ter no máximo 2000 caracteres.';
                  }
                  return null;
                },
                maxLength: 2000,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _enderecoController,
                onChanged: _aoDigitarEndereco,
                decoration: InputDecoration(
                  labelText: 'Endereço',
                  hintText: 'Comece a digitar o endereço...',
                  border: const OutlineInputBorder(),
                  suffixIcon: _buscandoSugestoes
                      ? const Padding(
                          padding: EdgeInsets.all(14),
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : null,
                ),
                validator: (valor) => valor == null || valor.trim().isEmpty
                    ? 'Informe o endereço ou use o GPS.'
                    : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _bairroController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Bairro',
                  border: OutlineInputBorder(),
                ),
                validator: (valor) {
                  final bairro = valor?.trim() ?? '';
                  if (bairro.isNotEmpty && bairro.length < 2) {
                    return 'Informe um bairro válido.';
                  }
                  if (bairro.length > 120) {
                    return 'O bairro deve ter no máximo 120 caracteres.';
                  }
                  return null;
                },
                maxLength: 120,
              ),

              if (_avisoSugestoes != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6, left: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_avisoSugestoes!, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      if (_avisoSugestoes!.contains('Não foi possível'))
                        TextButton.icon(
                          onPressed: _buscarAlternativaNominatim,
                          icon: const Icon(Icons.search),
                          label: const Text('Tentar busca alternativa'),
                        ),
                      if (_avisoSugestoes!.contains('Não foi possível') ||
                          _avisoSugestoes!.contains('busca alternativa também falhou'))
                        TextButton.icon(
                          onPressed: _selecionarPontoNoMapa,
                          icon: const Icon(Icons.map_outlined),
                          label: const Text('Marcar ponto direto no mapa'),
                        ),
                    ],
                  ),
                ),

              if (_sugestoes.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(top: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.grey.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Column(
                    children: [
                      for (final sugestao in _sugestoes)
                        Material(
                          color: Colors.white,
                          child: ListTile(
                            leading: Icon(
                              sugestao.estabelecimento
                                  ? Icons.storefront_outlined
                                  : Icons.route_outlined,
                              color: AppColors.primary,
                            ),
                            trailing: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (sugestao.selo?.isNotEmpty == true)
                                  Text(sugestao.selo!, style: const TextStyle(fontSize: 10, color: Colors.green)),
                                Chip(label: Text(sugestao.estabelecimento ? 'Estabelecimento' : 'Endereço')),
                              ],
                            ),
                            title: Text(sugestao.titulo),
                            subtitle: sugestao.subtitulo.isEmpty
                                ? null
                                : Text(sugestao.subtitulo),
                            onTap: () => _escolherSugestao(sugestao),
                          ),
                        ),
                    ],
                  ),
                ),
              if (_sugestoes.isNotEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 3, left: 4),
                  child: Text('Dados cartográficos © OpenStreetMap contributors',
                      style: TextStyle(fontSize: 10, color: Colors.grey)),
                ),

              const SizedBox(height: 10),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _buscandoLocalizacao ? null : _usarGPS,
                  icon: _buscandoLocalizacao
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location),
                  label: Text(
                    _buscandoLocalizacao
                        ? 'Buscando localização...'
                        : 'Usar localização do celular',
                  ),
                ),
              ),

              if (_latitude != null && _longitude != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Coordenadas: $_latitude, $_longitude',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],

              const SizedBox(height: 16),
              if (!widget.cloudinaryService.configurado)
                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Fotos ainda indisponíveis. O relato pode ser enviado '
                    'sem foto enquanto o serviço não for configurado.',
                    style: TextStyle(color: Colors.deepOrange),
                  ),
                ),
              if (_foto == null)
                OutlinedButton.icon(
                  onPressed: _salvando ? null : _escolherFoto,
                  icon: const Icon(Icons.add_a_photo_outlined),
                  label: const Text('Adicionar uma foto (opcional)'),
                )
              else ...[
                Semantics(
                  label: 'Prévia da foto anexada ao relato',
                  image: true,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.memory(
                      _foto!,
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    TextButton.icon(
                      onPressed: _salvando ? null : _escolherFoto,
                      icon: const Icon(Icons.swap_horiz),
                      label: const Text('Trocar foto'),
                    ),
                    TextButton.icon(
                      onPressed: _salvando
                          ? null
                          : () => setState(() => _foto = null),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Remover'),
                    ),
                  ],
                ),
              ],
              if (_enviandoFoto) ...[
                LinearProgressIndicator(value: _progressoUpload),
                const SizedBox(height: 6),
                Text(
                  'Enviando foto ${(100 * _progressoUpload).round()}%',
                  style: const TextStyle(fontSize: 12, color: AppColors.text),
                ),
              ],
              const SizedBox(height: 16),

              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _salvando ? null : _registrarOcorrencia,
                  icon: _salvando
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send),
                  label: Text(
                    _salvando ? 'Enviando...' : 'Enviar ocorrência',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.orange,
                    foregroundColor: AppColors.dark,
                    padding: const EdgeInsets.symmetric(vertical: 15),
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

// COMPONENTE DE TELA
class SectionPage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String message;

  const SectionPage({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Icon(icon, size: 42, color: AppColors.primary),
            const SizedBox(height: 20),
            Text(
              title,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              description,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.text,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 30),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.engineering_outlined,
                    color: AppColors.secondary,
                    size: 35,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.text,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ERRO DE CONEXÃO COM FIREBASE
class FirebaseErrorApp extends StatelessWidget {
  final String error;

  const FirebaseErrorApp({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.cloud_off, size: 60, color: Colors.red),
                const SizedBox(height: 20),
                Semantics(liveRegion: true, child: Text(
                  'Não foi possível conectar ao Firebase',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                )),
                const SizedBox(height: 12),
                Text(
                  error,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
