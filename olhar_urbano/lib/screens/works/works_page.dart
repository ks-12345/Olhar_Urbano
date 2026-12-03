import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../models/road_block_model.dart';
import '../../utils/firestore_collections.dart';
import '../../models/work_model.dart';
import '../../theme/app_colors.dart';
import '../../utils/helpers.dart';

// OBRAS PÚBLICAS (coleção "obras" do Firestore)
class WorksPage extends StatefulWidget {
  WorksPage({super.key, FirebaseFirestore? firestore})
    : firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore firestore;

  @override
  State<WorksPage> createState() => _WorksPageState();
}

class _WorksPageState extends State<WorksPage> {
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _stream = widget
      .firestore
      .collection(FirestoreCollections.works)
      .snapshots();
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _roadBlocksStream =
      widget.firestore.collection(FirestoreCollections.roadBlocks).snapshots();

  String _filtro = 'todas';

  static const _filtros = {
    'todas': 'Todas',
    'em_andamento': 'Em andamento',
    'planejada': 'Planejadas',
    'concluida': 'Concluídas',
  };

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const MensagemCentral(
              icone: Icons.cloud_off,
              titulo: 'Não foi possível carregar as obras',
              detalhe: 'Verifique sua conexão e as regras do Firestore.',
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: Semantics(liveRegion: true, label: 'Carregando obras e interdicoes', child: CircularProgressIndicator()));
          }

          final todas = snapshot.data!.docs.map(Work.fromDoc).toList()
            ..sort(
              (a, b) => (b.criadoEm ?? DateTime(2000)).compareTo(
                a.criadoEm ?? DateTime(2000),
              ),
            );

          final obras = _filtro == 'todas'
              ? todas
              : todas.where((w) => w.status == _filtro).toList();

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const SizedBox(height: 8),
              const Icon(
                Icons.construction_outlined,
                size: 42,
                color: AppColors.primary,
              ),
              const SizedBox(height: 14),
              const Text(
                'Obras públicas',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: AppColors.dark,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${todas.length} ${todas.length == 1 ? 'obra' : 'obras'} '
                'acompanhadas na sua cidade.',
                style: const TextStyle(color: AppColors.text),
              ),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final f in _filtros.entries)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(
                            f.value,
                            style: const TextStyle(fontSize: 12),
                          ),
                          selected: _filtro == f.key,
                          onSelected: (_) => setState(() => _filtro = f.key),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (obras.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 40),
                  child: MensagemCentral(
                    icone: Icons.engineering_outlined,
                    titulo: 'Nenhuma obra por aqui',
                    detalhe:
                        'Quando houver obras cadastradas, '
                        'elas aparecerão nesta lista.',
                  ),
                )
              else
                for (final obra in obras) _CartaoObra(obra: obra),
              const SizedBox(height: 28),
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: _roadBlocksStream,
                builder: (context, blockSnapshot) {
                  if (blockSnapshot.hasError) {
                    return const MensagemCentral(
                      icone: Icons.cloud_off,
                      titulo: 'Não foi possível carregar as interdições',
                      detalhe: 'Verifique sua conexão e tente novamente.',
                    );
                  }
                  if (blockSnapshot.connectionState ==
                          ConnectionState.waiting &&
                      !blockSnapshot.hasData) {
                    return const Center(child: Semantics(liveRegion: true, label: 'Carregando obras e interdicoes', child: CircularProgressIndicator()));
                  }
                  final blocks = (blockSnapshot.data?.docs ?? [])
                      .map(RoadBlock.fromDoc)
                      .toList();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Interdições',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: AppColors.dark,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (blocks.isEmpty)
                        const Text(
                          'Nenhuma interdição cadastrada no momento.',
                          style: TextStyle(color: AppColors.text),
                        )
                      else
                        for (final block in blocks)
                          _CartaoInterdicao(block: block),
                    ],
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CartaoInterdicao extends StatelessWidget {
  const _CartaoInterdicao({required this.block});

  final RoadBlock block;

  @override
  Widget build(BuildContext context) {
    final periodo = [
      if (block.inicio != null) 'Início: ${formatarData(block.inicio)}',
      if (block.fim != null) 'Fim: ${formatarData(block.fim)}',
    ].join(' · ');
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.deepPurple.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.block, color: Colors.deepPurple),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  block.titulo,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.dark,
                  ),
                ),
              ),
              StatusChip(status: block.status),
            ],
          ),
          if (block.descricao.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              block.descricao,
              style: const TextStyle(color: AppColors.text),
            ),
          ],
          if (periodo.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(periodo, style: const TextStyle(color: AppColors.text)),
          ],
        ],
      ),
    );
  }
}

class _CartaoObra extends StatelessWidget {
  final Work obra;

  const _CartaoObra({required this.obra});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.construction,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  obra.titulo,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.dark,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              StatusChip(status: obra.status),
            ],
          ),
          if (obra.descricao.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              obra.descricao,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.text,
                height: 1.4,
              ),
            ),
          ],
          if (obra.endereco.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.place_outlined, size: 16, color: Colors.grey),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    obra.endereco,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ),
              ],
            ),
          ],
          if (obra.periodoFim != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.event_outlined, size: 16, color: Colors.grey),
                const SizedBox(width: 6),
                Text(
                  'Previsão: ${formatarData(obra.periodoFim)}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
