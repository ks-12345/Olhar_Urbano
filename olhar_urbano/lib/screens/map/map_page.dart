import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../models/occurrence_model.dart';
import '../../models/road_block_model.dart';
import '../../models/work_model.dart';
import '../../services/support_service.dart';
import '../../theme/app_colors.dart';
import '../../utils/helpers.dart';
import '../../utils/occurrence_filters.dart';
import '../../utils/firestore_collections.dart';
import '../../widgets/occurrence_report_button.dart';

// MAPA URBANO (OpenStreetMap, sem chave de API)
class MapPage extends StatefulWidget {
  MapPage({super.key, FirebaseAuth? firebaseAuth, FirebaseFirestore? firestore, SupportService? supportService})
    : firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
      firestore = firestore ?? FirebaseFirestore.instance,
      supportService = supportService ?? SupportService(firestore: firestore ?? FirebaseFirestore.instance);

  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;
  final SupportService supportService;

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  // Limeira - SP
  static const LatLng _centroPadrao = LatLng(-22.5659, -47.4017);

  final MapController _mapController = MapController();

  late final Stream<QuerySnapshot<Map<String, dynamic>>> _ocorrenciasStream =
      widget.firestore
          .collection(FirestoreCollections.occurrences)
          .where('visivel', isEqualTo: true)
          .orderBy('criadoEm', descending: true)
          .limit(500)
          .snapshots();
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _obrasStream = widget
      .firestore
      .collection(FirestoreCollections.works)
      .snapshots();
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _roadBlocksStream =
      widget.firestore.collection(FirestoreCollections.roadBlocks).snapshots();

  bool _mostrarOcorrencias = true;
  bool _mostrarObras = true;
  bool _mostrarInterdicoes = true;
  bool _modoLista = false;
  LatLng? _localizacaoUsuario;
  bool _expandirFiltros = false;
  String? _filtroCategoria;
  String? _filtroStatus;
  PeriodFilter _filtroPeriodo = PeriodFilter.all;
  final TextEditingController _bairroFiltroController = TextEditingController();

  List<Occurrence> _ocorrencias = [];
  List<Work> _obras = [];
  List<RoadBlock> _interdicoes = [];

  OccurrenceFilters get _filtros => OccurrenceFilters(
    categoryId: _filtroCategoria,
    status: _filtroStatus,
    bairro: _bairroFiltroController.text,
    period: _filtroPeriodo,
  );

  List<Occurrence> get _ocorrenciasFiltradas => _filtros.apply(_ocorrencias);

  Future<void> _alternarLista(bool lista) async {
    setState(() => _modoLista = lista);
    if (!lista || _localizacaoUsuario != null) return;
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever ||
          permission == LocationPermission.unableToDetermine ||
          !await Geolocator.isLocationServiceEnabled()) {
        return;
      }
      final position = await Geolocator.getCurrentPosition();
      if (mounted) {
        setState(() => _localizacaoUsuario = LatLng(position.latitude, position.longitude));
      }
    } catch (error, stackTrace) {
      debugPrint('Não foi possível obter a localização para calcular distâncias: $error\n$stackTrace');
    }
  }

  String _distanciaLabel(double? latitude, double? longitude) {
    final origem = _localizacaoUsuario;
    if (origem == null || latitude == null || longitude == null) return '';
    final km = const Distance().as(
      LengthUnit.Kilometer,
      origem,
      LatLng(latitude, longitude),
    );
    return km < 1 ? ' · ${(km * 1000).round()} m de distância' : ' · ${km.toStringAsFixed(1)} km de distância';
  }

  List<LatLng> get _pontos => [
    if (_mostrarOcorrencias)
      for (final o in _ocorrenciasFiltradas.where((o) => o.temLocalizacao))
        LatLng(o.lat, o.lng),
    if (_mostrarObras)
      for (final w in _obras.where((w) => w.temLocalizacao))
        LatLng(w.lat, w.lng),
    if (_mostrarInterdicoes)
      for (final r in _interdicoes.where((r) => r.temLocalizacao))
        LatLng(r.lat!, r.lng!),
  ];

  @override
  void dispose() {
    _bairroFiltroController.dispose();
    super.dispose();
  }

  void _centralizar() {
    final pontos = _pontos;

    if (pontos.isEmpty) {
      _mapController.move(_centroPadrao, 13);
    } else if (pontos.length == 1) {
      _mapController.move(pontos.first, 16);
    } else {
      _mapController.fitCamera(
        CameraFit.coordinates(
          coordinates: pontos,
          padding: const EdgeInsets.all(70),
        ),
      );
    }
  }

  IconData _iconeStatus(String status) => switch (grupoStatus(status)) {
    'resolvida' => Icons.check_circle,
    'andamento' => Icons.engineering_outlined,
    'aberta' => Icons.schedule,
    'planejada' => Icons.event_available,
    _ => Icons.help_outline,
  };

  Marker _marcador({
    required LatLng ponto,
    required Color cor,
    required IconData icone,
    required IconData iconeStatus,
    required String descricaoAcessivel,
    required VoidCallback aoTocar,
  }) {
    return Marker(
      point: ponto,
      width: 48,
      height: 48,
      alignment: Alignment.topCenter,
      child: Semantics(
        button: true,
        label: descricaoAcessivel,
        onTap: aoTocar,
        child: GestureDetector(
        onTap: aoTocar,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Icon(Icons.location_on, color: cor, size: 44),
            Padding(
              padding: const EdgeInsets.only(top: 7),
              child: Icon(
                icone,
                color: cor == AppColors.primary || cor == const Color(0xFF6A4C93)
                    ? Colors.white
                    : AppColors.dark,
                size: 15,
              ),
            ),
            Positioned(
              right: 1,
              top: 0,
              child: DecoratedBox(
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: Padding(
                  padding: const EdgeInsets.all(1),
                  child: Icon(iconeStatus, size: 13, color: AppColors.dark),
                ),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }

  void _detalhesOcorrencia(Occurrence o) {
    _abrirDetalhes(
      icone: o.isPositive
          ? Icons.thumb_up_alt_outlined
          : iconeCategoria(o.categoryId),
      titulo: o.categoryName,
      status: o.status,
      endereco: o.bairro,
      descricao: o.descricao,
      rodape: 'Registrada em ${formatarData(o.criadoEm)}',
      photoUrl: o.photoUrl,
      impacto: o.impacto,
      apoiosCount: o.apoiosCount,
      occurrenceId: o.id,
      isPositive: o.isPositive,
      supportService: widget.supportService,
    );
  }

  void _detalhesObra(Work w) {
    _abrirDetalhes(
      icone: Icons.construction,
      titulo: w.titulo,
      status: w.status,
      endereco: w.endereco,
      descricao: w.descricao,
      rodape: w.periodoFim == null
          ? null
          : 'Previsão de conclusão: ${formatarData(w.periodoFim)}',
    );
  }

  void _detalhesInterdicao(RoadBlock block) {
    final periodo = [
      if (block.inicio != null) 'Início: ${formatarData(block.inicio)}',
      if (block.fim != null) 'Fim: ${formatarData(block.fim)}',
    ].join(' · ');
    _abrirDetalhes(
      icone: Icons.block,
      titulo: block.titulo,
      status: block.status,
      endereco: '',
      descricao: block.descricao,
      rodape: periodo.isEmpty ? null : periodo,
    );
  }

  void _abrirDetalhes({
    required IconData icone,
    required String titulo,
    required String status,
    required String endereco,
    required String descricao,
    String? rodape,
    String? photoUrl,
    String? impacto,
    int? apoiosCount,
    String? occurrenceId,
    bool isPositive = false,
    SupportService? supportService,
  }) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                runSpacing: 8,
                children: [
                  Icon(icone, color: AppColors.primary, size: 26),
                  Text(
                    titulo,
                    softWrap: true,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.dark,
                    ),
                  ),
                  StatusChip(status: status),
                ],
              ),
              if (endereco.isNotEmpty) ...[
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.place_outlined,
                      size: 18,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        endereco,
                        style: const TextStyle(color: AppColors.text),
                      ),
                    ),
                  ],
                ),
              ],
              if (descricao.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  descricao,
                  style: const TextStyle(color: AppColors.text, height: 1.4),
                ),
              ],
              if (isPositive) ...[
                const SizedBox(height: 12),
                const Chip(
                  avatar: Icon(Icons.thumb_up_alt_outlined, size: 18),
                  label: Text('Ponto positivo'),
                ),
              ],
              if (impacto != null) ...[
                const SizedBox(height: 12),
                Text(
                  'Impacto percebido: ${rotuloImpacto(impacto)}',
                  style: const TextStyle(color: AppColors.text),
                ),
              ],
              if (photoUrl != null) ...[
                const SizedBox(height: 14),
                Semantics(
                  label: isPositive
                      ? 'Foto do ponto positivo'
                      : 'Foto da ocorrência',
                  image: true,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      photoUrl,
                      width: double.infinity,
                      height: 210,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return const SizedBox(
                          height: 210,
                          child: Center(child: CircularProgressIndicator()),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) =>
                          const SizedBox(
                            height: 100,
                            child: Center(
                              child: Text('Não foi possível carregar a foto.'),
                            ),
                          ),
                    ),
                  ),
                ),
              ],
              if (occurrenceId != null && apoiosCount != null) ...[
                const SizedBox(height: 16),
                _BotaoApoiar(
                  occurrenceId: occurrenceId,
                  apoiosCount: apoiosCount,
                  firebaseAuth: widget.firebaseAuth,
                  firestore: widget.firestore,
                  supportService: supportService ?? widget.supportService,
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'Relatos e apoios da comunidade não equivalem a uma '
                    'verificação oficial.',
                    style: TextStyle(fontSize: 12, color: AppColors.text),
                  ),
                ),
                const SizedBox(height: 8),
                OccurrenceReportButton(
                  occurrenceId: occurrenceId,
                  firebaseAuth: widget.firebaseAuth,
                  firestore: widget.firestore,
                ),
              ],
              if (rodape != null) ...[
                const SizedBox(height: 14),
                Text(
                  rodape,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _filtrosAtivosLabel() {
    final active = <String>[
      if (_filtroCategoria != null)
        'Categoria: ${_categorias[_filtroCategoria] ?? _filtroCategoria}',
      if (_filtroStatus != null)
        'Status: ${_filtroStatus!.replaceAll('_', ' ')}',
      if (_bairroFiltroController.text.trim().isNotEmpty)
        'Bairro: ${_bairroFiltroController.text.trim()}',
      if (_filtroPeriodo == PeriodFilter.last7Days) 'Últimos 7 dias',
      if (_filtroPeriodo == PeriodFilter.last30Days) 'Últimos 30 dias',
    ];
    return active.join(' · ');
  }

  static const _categorias = {
    'acessibilidade': 'Acessibilidade',
    'infraestrutura': 'Infraestrutura',
    'seguranca_risco': 'Segurança e risco',
    'pontos_positivos': 'Pontos positivos',
    'obras_interdicoes': 'Obras e interdições',
  };

  static const _status = {
    'registrada': 'Aguardando análise',
    'em_analise': 'Em análise',
    'em_andamento': 'Em andamento',
    'resolvida': 'Resolvida',
  };

  Widget _filtroDropdown<T>({
    required String label,
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        border: const OutlineInputBorder(),
      ),
      items: items,
      onChanged: onChanged,
    );
  }

  Widget _chipCategoria(String? id, String label) {
    final selected = _filtroCategoria == id;
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Categoria: $label',
      button: true,
      selected: selected,
      onTap: () => setState(() => _filtroCategoria = id),
      child: ExcludeSemantics(
        child: ChoiceChip(
          label: Text(label),
          selected: selected,
          showCheckmark: selected,
          selectedColor: scheme.primary,
          checkmarkColor: scheme.onPrimary,
          backgroundColor: scheme.surface,
          side: BorderSide(color: scheme.outline, width: 1),
          labelStyle: TextStyle(color: selected ? scheme.onPrimary : scheme.onSurface),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          onSelected: (_) => setState(() => _filtroCategoria = id),
        ),
      ),
    );
  }

  Widget _chipCamada({required String label, required int count, required bool selected, required ValueChanged<bool> onSelected}) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: '$label, $count',
      button: true,
      selected: selected,
      onTap: () => onSelected(!selected),
      child: ExcludeSemantics(
        child: FilterChip(
          label: Text('$label ($count)'),
          selected: selected,
          showCheckmark: selected,
          selectedColor: scheme.primary,
          checkmarkColor: scheme.onPrimary,
          backgroundColor: scheme.surface,
          side: BorderSide(color: scheme.outline, width: 1),
          labelStyle: TextStyle(color: selected ? scheme.onPrimary : scheme.onSurface),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          onSelected: onSelected,
        ),
      ),
    );
  }

  Widget _grupoRolavel({required String label, required Widget child}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(left: 4, top: 4, bottom: 2),
        child: Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700)),
      ),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: child,
      ),
    ],
  );

  Widget _filtrosCard(bool carregando) {
    return Card(
      color: Colors.white,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 340),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Mapa de Limeira', style: Theme.of(context).textTheme.titleLarge),
              const Text('Explore as ocorrências da nossa cidade'),
              const Row(
                children: [
                  Icon(
                    Icons.place_outlined,
                    size: 18,
                    color: AppColors.orangeDark,
                  ),
                  SizedBox(width: 4),
                  Expanded(child: Text('Limeira - SP')),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 4,
                runSpacing: 4,
                children: [
                  const Icon(Icons.map_outlined, color: AppColors.primary),
                  SizedBox(
                    width: MediaQuery.sizeOf(context).width - 120,
                    child: Text(
                      _filtros.isActive
                          ? 'Filtros ativos'
                          : 'Ocorrências e obras',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (_filtros.isActive)
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _filtroCategoria = null;
                          _filtroStatus = null;
                          _filtroPeriodo = PeriodFilter.all;
                          _bairroFiltroController.clear();
                        });
                      },
                      child: const Text('Limpar filtros'),
                    ),
                  IconButton(
                    tooltip: _expandirFiltros ? 'Ocultar filtros' : 'Filtrar',
                    onPressed: () =>
                        setState(() => _expandirFiltros = !_expandirFiltros),
                    constraints: const BoxConstraints.tightFor(width: 48, height: 48),
                    icon: Icon(
                      _expandirFiltros ? Icons.expand_less : Icons.filter_list,
                    ),
                  ),
                  if (carregando)
                    Semantics(
                      liveRegion: true,
                      label: 'Carregando ocorrências, obras e interdições',
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                ],
              ),
              _grupoRolavel(
                label: 'Categorias',
                child: Row(spacing: 6, children: [
                  _chipCategoria(null, 'Todos'),
                  for (final entry in _categorias.entries) _chipCategoria(entry.key, entry.value),
                ]),
              ),
              _grupoRolavel(
                label: 'Visualização',
                child: SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('Mapa'), icon: Icon(Icons.map_outlined)),
                    ButtonSegment(value: true, label: Text('Lista'), icon: Icon(Icons.view_list_outlined)),
                  ],
                  selected: {_modoLista},
                  showSelectedIcon: true,
                  style: ButtonStyle(
                    minimumSize: const WidgetStatePropertyAll(Size(0, 44)),
                    visualDensity: VisualDensity.standard,
                  ),
                  onSelectionChanged: (values) => _alternarLista(values.first),
                ),
              ),
              _grupoRolavel(
                label: 'Camadas do mapa e da lista',
                child: Row(spacing: 6, children: [
                  _chipCamada(label: 'Ocorrências', count: _ocorrenciasFiltradas.length, selected: _mostrarOcorrencias, onSelected: (value) => setState(() => _mostrarOcorrencias = value)),
                  _chipCamada(label: 'Obras', count: _obras.length, selected: _mostrarObras, onSelected: (value) => setState(() => _mostrarObras = value)),
                  _chipCamada(label: 'Interdições', count: _interdicoes.length, selected: _mostrarInterdicoes, onSelected: (value) => setState(() => _mostrarInterdicoes = value)),
                ]),
              ),
              if (_filtros.isActive)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    _filtrosAtivosLabel(),
                    style: const TextStyle(fontSize: 12, color: AppColors.text),
                  ),
                ),
              if (_expandirFiltros) ...[
                const SizedBox(height: 8),
                _filtroDropdown<String>(
                  label: 'Categoria',
                  value: _filtroCategoria,
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Todas')),
                    for (final entry in _categorias.entries)
                      DropdownMenuItem(
                        value: entry.key,
                        child: Text(entry.value),
                      ),
                  ],
                  onChanged: (value) =>
                      setState(() => _filtroCategoria = value),
                ),
                const SizedBox(height: 8),
                _filtroDropdown<String>(
                  label: 'Status',
                  value: _filtroStatus,
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Todos')),
                    for (final entry in _status.entries)
                      DropdownMenuItem(
                        value: entry.key,
                        child: Text(entry.value),
                      ),
                  ],
                  onChanged: (value) => setState(() => _filtroStatus = value),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _bairroFiltroController,
                  decoration: const InputDecoration(
                    labelText: 'Bairro',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 8),
                _filtroDropdown<PeriodFilter>(
                  label: 'Período',
                  value: _filtroPeriodo,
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
                  onChanged: (value) => setState(
                    () => _filtroPeriodo = value ?? PeriodFilter.all,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _ocorrenciasStream,
      builder: (context, snapOcorrencias) {
        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _obrasStream,
          builder: (context, snapObras) {
            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _roadBlocksStream,
              builder: (context, snapRoadBlocks) {
                _ocorrencias = (snapOcorrencias.data?.docs ?? [])
                    .map(Occurrence.fromDoc)
                    .toList();
                _obras = (snapObras.data?.docs ?? [])
                    .map(Work.fromDoc)
                    .toList();
                _interdicoes = (snapRoadBlocks.data?.docs ?? [])
                    .map(RoadBlock.fromDoc)
                    .toList();
                final ocorrencias = _ocorrenciasFiltradas;

                final marcadores = <Marker>[
                  if (_mostrarOcorrencias)
                    for (final o in ocorrencias.where((o) => o.temLocalizacao))
                      _marcador(
                        ponto: LatLng(o.lat, o.lng),
                        cor: o.isPositive
                            ? AppColors.secondary
                            : grupoStatus(o.status) == 'resolvida'
                            ? AppColors.primary
                            : const Color(0xFFD9534F),
                        icone: o.isPositive
                            ? Icons.thumb_up_alt
                            : iconeCategoria(o.categoryId),
                        iconeStatus: _iconeStatus(o.status),
                        descricaoAcessivel: '${o.isPositive ? 'Ponto positivo' : 'Ocorrência ${o.categoryName}'}, status ${_status[o.status] ?? o.status}, bairro ${o.bairro}',
                        aoTocar: () => _detalhesOcorrencia(o),
                      ),
                  if (_mostrarObras)
                    for (final w in _obras.where((w) => w.temLocalizacao))
                      _marcador(
                        ponto: LatLng(w.lat, w.lng),
                        cor: AppColors.orange,
                        icone: Icons.construction,
                        iconeStatus: _iconeStatus(w.status),
                        descricaoAcessivel: 'Obra ${w.titulo}, status ${w.status}, ${w.endereco}',
                        aoTocar: () => _detalhesObra(w),
                      ),
                  if (_mostrarInterdicoes)
                    for (final r in _interdicoes.where((r) => r.temLocalizacao))
                      _marcador(
                        ponto: LatLng(r.lat!, r.lng!),
                        cor: const Color(0xFF6A4C93),
                        icone: Icons.block,
                        iconeStatus: _iconeStatus(r.status),
                        descricaoAcessivel: 'Interdição ${r.titulo}, status ${r.status}',
                        aoTocar: () => _detalhesInterdicao(r),
                      ),
                ];

                final erro =
                    snapOcorrencias.hasError ||
                    snapObras.hasError ||
                    snapRoadBlocks.hasError;
                final carregando =
                    snapOcorrencias.connectionState ==
                        ConnectionState.waiting ||
                    snapObras.connectionState == ConnectionState.waiting ||
                    snapRoadBlocks.connectionState == ConnectionState.waiting;

                if (_modoLista) {
                  final itens = <Widget>[
                    if (_mostrarOcorrencias)
                      for (final o in ocorrencias)
                        Card(
                          child: ListTile(
                            leading: Icon(o.isPositive ? Icons.thumb_up_alt_outlined : iconeCategoria(o.categoryId)),
                            title: Text(o.categoryName),
                            subtitle: Text('${o.bairro.isEmpty ? 'Endereço não informado' : o.bairro}\nStatus: ${_status[o.status] ?? o.status}${_distanciaLabel(o.lat, o.lng)}'),
                            isThreeLine: true,
                            onTap: () => _detalhesOcorrencia(o),
                          ),
                        ),
                    if (_mostrarObras)
                      for (final w in _obras)
                        Card(child: ListTile(leading: const Icon(Icons.construction), title: Text(w.titulo), subtitle: Text('${w.endereco.isEmpty ? 'Endereço não informado' : w.endereco}\nStatus: ${w.status}${_distanciaLabel(w.lat, w.lng)}'), isThreeLine: true, onTap: () => _detalhesObra(w))),
                    if (_mostrarInterdicoes)
                      for (final r in _interdicoes)
                        Card(child: ListTile(leading: const Icon(Icons.block), title: Text(r.titulo), subtitle: Text('Endereço não informado\nStatus: ${r.status}${_distanciaLabel(r.lat, r.lng)}'), isThreeLine: true, onTap: () => _detalhesInterdicao(r))),
                  ];
                  if (erro) {
                    return Column(children: [
                      _filtrosCard(false),
                      Expanded
                      (child: Center(
                        child: Semantics(liveRegion: true, 
                      child: Text('Não foi possível carregar os dados. Verifique a conexão e tente novamente.')))),
                    ]);
                  }
                  if (carregando && snapOcorrencias.data == null && snapObras.data == null && snapRoadBlocks.data == null) {
                    return Column(children: [
                      _filtrosCard(true),
                    Expanded(child: Center(child: Semantics(liveRegion: true, label: 'Carregando ocorrências, obras e interdições', child: CircularProgressIndicator()))),
                    ]);
                  }
                  if (itens.isEmpty) {
                    return Column(children: [
                      _filtrosCard(false),
                      Expanded(child: Center(child: Semantics(liveRegion: true, child: Text('Nenhum registro encontrado com os filtros selecionados.')))),
                    ]);
                  }
                  return Column(children: [
                    _filtrosCard(carregando),
                    Expanded(child: Semantics(
                      label: 'Lista de ocorrências, obras e interdições',
                      child: ListView(padding: const EdgeInsets.fromLTRB(12, 8, 12, 24), children: itens),
                    )),
                  ]);
                }

                return Stack(
                  children: [
                    FlutterMap(
                      mapController: _mapController,
                      options: const MapOptions(
                        initialCenter: _centroPadrao,
                        initialZoom: 13,
                        minZoom: 3,
                        maxZoom: 19,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.example.olhar_urbano',
                        ),
                        MarkerLayer(markers: marcadores),
                        RichAttributionWidget(
                          attributions: [
                            TextSourceAttribution('OpenStreetMap contributors'),
                          ],
                        ),
                      ],
                    ),
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: _filtrosCard(carregando),
                        ),
                      ),
                    ),
                    if (!erro &&
                        !carregando &&
                        _mostrarOcorrencias &&
                        ocorrencias.isEmpty)
                      Positioned(
                        left: 16,
                        right: 72,
                        bottom: 24,
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(
                              _filtros.isActive
                                  ? 'Nenhuma ocorrência encontrada com esses filtros.'
                                  : 'Nenhuma ocorrência visível cadastrada.',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                    if (erro)
                      Positioned(
                        left: 16,
                        right: 72,
                        bottom: 24,
                        child: Card(
                          color: Colors.white,
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: Semantics(
                              liveRegion: true,
                              child: Text(
                                'N\u00e3o foi poss\u00edvel carregar os dados do mapa. '
                                'Verifique sua conex\u00e3o e as regras do Firestore.',
                              ),
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      right: 16,
                      bottom: 24,
                      child: FloatingActionButton(
                        heroTag: 'centralizar_mapa',
                        backgroundColor: AppColors.orange,
                        foregroundColor: AppColors.dark,
                        onPressed: _centralizar,
                        child: const Icon(Icons.center_focus_strong),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }
}


class _BotaoApoiar extends StatefulWidget {
  const _BotaoApoiar({
    required this.occurrenceId,
    required this.apoiosCount,
    required this.firebaseAuth,
    required this.firestore,
    required this.supportService,
  });

  final String occurrenceId;
  final int apoiosCount;
  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;
  final SupportService supportService;

  @override
  State<_BotaoApoiar> createState() => _BotaoApoiarState();
}

class _BotaoApoiarState extends State<_BotaoApoiar> {
  bool _enviando = false;
  int? _contadorOtimista;
  bool? _apoioOtimista;

  Future<void> _apoiar(int contadorAtual) async {
    final user = widget.firebaseAuth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Entre na sua conta para apoiar esta ocorrência.')),
      );
      return;
    }
    if (_enviando || _apoioOtimista == true) return;

    setState(() {
      _enviando = true;
      _contadorOtimista = contadorAtual + 1;
      _apoioOtimista = true;
    });
    try {
      await widget.supportService.apoiar(occurrenceId: widget.occurrenceId, userId: user.uid);
      if (!mounted) return;
      setState(() => _enviando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seu apoio foi registrado.')),
      );
    } on StateError catch (error) {
      if (!mounted) return;
      setState(() {
        _contadorOtimista = null;
        _apoioOtimista = null;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _contadorOtimista = null;
        _apoioOtimista = null;
      });
      final mensagem = error is FirebaseException && error.code == 'permission-denied'
          ? 'Sua conta não pode apoiar esta ocorrência. Verifique se ela está bloqueada.'
          : 'Não foi possível registrar o apoio. Tente novamente.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mensagem)),
      );
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = widget.firebaseAuth.currentUser?.uid;
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: widget.firestore.collection(FirestoreCollections.occurrences)
          .doc(widget.occurrenceId).snapshots(),
      builder: (context, occurrenceSnapshot) => StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: userId == null ? null : widget.firestore
            .collection(FirestoreCollections.supports)
            .doc('${widget.occurrenceId}_$userId').snapshots(),
        builder: (context, supportSnapshot) {
          if (occurrenceSnapshot.hasError || (userId != null && supportSnapshot.hasError)) {
            return const Text('Não foi possível verificar os dados do apoio.');
          }
          if (!occurrenceSnapshot.hasData || (userId != null && !supportSnapshot.hasData)) {
            return SizedBox(
              height: 48,
              child: Center(child: Semantics(label: 'Verificando apoio e contador', child: CircularProgressIndicator())),
            );
          }
          final liveCount = (occurrenceSnapshot.data!.data()?['apoiosCount'] as num?)?.toInt() ?? widget.apoiosCount;
          final count = _contadorOtimista == null ? liveCount :
              (_contadorOtimista! > liveCount ? _contadorOtimista! : liveCount);
          final supported = _apoioOtimista ?? (userId != null && (supportSnapshot.data?.exists ?? false));
          final label = supported
              ? (count <= 1 ? 'Você apoiou ($count)' : 'Você e mais ${count - 1} apoiaram')
              : (_enviando ? 'Registrando apoio...' : 'Apoiar ($count)');
          return SizedBox(
            width: double.infinity,
            child: supported
                ? Semantics(liveRegion: true, label: label, child: Text(label))
                : ElevatedButton.icon(
                    onPressed: _enviando ? null : () => _apoiar(count),
                    icon: _enviando
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.thumb_up_alt_outlined),
                    label: Text(label),
                  ),
          );
        },
      ),
    );
  }
}
