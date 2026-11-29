import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../models/occurrence_model.dart';
import '../../models/work_model.dart';
import '../../theme/app_colors.dart';
import '../../utils/helpers.dart';

// MAPA URBANO (OpenStreetMap, sem chave de API)
class MapPage extends StatefulWidget {
  MapPage({
    super.key,
    FirebaseFirestore? firestore,
  }) : firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore firestore;

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  // Limeira - SP
  static const LatLng _centroPadrao = LatLng(-22.5659, -47.4017);

  final MapController _mapController = MapController();

  late final Stream<QuerySnapshot<Map<String, dynamic>>> _ocorrenciasStream =
      widget.firestore
          .collection('occurrences')
          .where('visivel', isEqualTo: true)
          .snapshots();
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _obrasStream =
      widget.firestore.collection('works').snapshots();

  bool _mostrarOcorrencias = true;
  bool _mostrarObras = true;

  List<Occurrence> _ocorrencias = [];
  List<Work> _obras = [];

  List<LatLng> get _pontos => [
        if (_mostrarOcorrencias)
          for (final o in _ocorrencias.where((o) => o.temLocalizacao))
            LatLng(o.lat, o.lng),
        if (_mostrarObras)
          for (final w in _obras.where((w) => w.temLocalizacao))
            LatLng(w.lat, w.lng),
      ];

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

  Marker _marcador({
    required LatLng ponto,
    required Color cor,
    required IconData icone,
    required VoidCallback aoTocar,
  }) {
    return Marker(
      point: ponto,
      width: 44,
      height: 44,
      alignment: Alignment.topCenter,
      child: GestureDetector(
        onTap: aoTocar,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Icon(Icons.location_on, color: cor, size: 44),
            Padding(
              padding: const EdgeInsets.only(top: 7),
              child: Icon(icone, color: Colors.white, size: 15),
            ),
          ],
        ),
      ),
    );
  }

  void _detalhesOcorrencia(Occurrence o) {
    _abrirDetalhes(
      icone: iconeCategoria(o.categoryId),
      titulo: o.categoryName,
      status: o.status,
      endereco: o.bairro,
      descricao: o.descricao,
      rodape: 'Registrada em ${formatarData(o.criadoEm)}',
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

  void _abrirDetalhes({
    required IconData icone,
    required String titulo,
    required String status,
    required String endereco,
    required String descricao,
    String? rodape,
  }) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icone, color: AppColors.primary, size: 26),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    titulo,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.dark,
                    ),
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
                  const Icon(Icons.place_outlined,
                      size: 18, color: Colors.grey),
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
            _ocorrencias = (snapOcorrencias.data?.docs ?? [])
                .map(Occurrence.fromDoc)
                .toList();
            _obras =
                (snapObras.data?.docs ?? []).map(Work.fromDoc).toList();

            final marcadores = <Marker>[
              if (_mostrarOcorrencias)
                for (final o in _ocorrencias.where((o) => o.temLocalizacao))
                  _marcador(
                    ponto: LatLng(o.lat, o.lng),
                    cor: grupoStatus(o.status) == 'resolvida'
                        ? AppColors.primary
                        : const Color(0xFFD9534F),
                    icone: iconeCategoria(o.categoryId),
                    aoTocar: () => _detalhesOcorrencia(o),
                  ),
              if (_mostrarObras)
                for (final w in _obras.where((w) => w.temLocalizacao))
                  _marcador(
                    ponto: LatLng(w.lat, w.lng),
                    cor: const Color(0xFFE08A1E),
                    icone: Icons.construction,
                    aoTocar: () => _detalhesObra(w),
                  ),
            ];

            final erro = snapOcorrencias.hasError || snapObras.hasError;
            final carregando =
                snapOcorrencias.connectionState == ConnectionState.waiting ||
                    snapObras.connectionState == ConnectionState.waiting;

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

                // FILTROS
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Card(
                        color: Colors.white,
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.map_outlined,
                                  color: AppColors.primary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Wrap(
                                  spacing: 8,
                                  children: [
                                    FilterChip(
                                      label: Text(
                                        'Ocorrências '
                                        '(${_ocorrencias.where((o) => o.temLocalizacao).length})',
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                      selected: _mostrarOcorrencias,
                                      onSelected: (v) => setState(
                                          () => _mostrarOcorrencias = v),
                                    ),
                                    FilterChip(
                                      label: Text(
                                        'Obras '
                                        '(${_obras.where((w) => w.temLocalizacao).length})',
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                      selected: _mostrarObras,
                                      onSelected: (v) =>
                                          setState(() => _mostrarObras = v),
                                    ),
                                  ],
                                ),
                              ),
                              if (carregando)
                                const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                if (erro)
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 24,
                    child: Card(
                      color: Colors.white,
                      child: const Padding(
                        padding: EdgeInsets.all(12),
                        child: Text(
                          'Não foi possível carregar os dados do mapa. '
                          'Verifique sua conexão e as regras do Firestore.',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                  ),

                // CENTRALIZAR
                Positioned(
                  right: 16,
                  bottom: 24,
                  child: FloatingActionButton.small(
                    heroTag: 'centralizar_mapa',
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primary,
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
  }
}
