import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:olhar_urbano/services/institutional_panel_service.dart';

void main() {
  test(
    'pagina ocorrências sem teto global e aplica filtros no servidor',
    () async {
      final firestore = FakeFirebaseFirestore();
      for (var index = 0; index < 5; index++) {
        await firestore.collection('occurrences').doc('occurrence-$index').set({
          'userId': 'citizen-$index',
          'categoryId': index.isEven ? 'infraestrutura' : 'acessibilidade',
          'descricao': 'Descrição válida para a ocorrência número $index.',
          'lat': -22.5,
          'lng': -47.4,
          'bairro': 'Centro',
          'status': index.isEven ? 'registrada' : 'resolvida',
          'visivel': index.isOdd,
          'criadoEm': Timestamp.fromDate(DateTime(2026, 1, index + 1)),
          'atualizadoEm': Timestamp.fromDate(DateTime(2026, 1, index + 1)),
        });
      }

      final service = InstitutionalPanelService(
        firestore: firestore,
        pageSize: 2,
      );
      final firstPage = await service.loadOccurrences();
      final secondPage = await service.loadOccurrences(
        after: firstPage.lastDocument,
      );
      final thirdPage = await service.loadOccurrences(
        after: secondPage.lastDocument,
      );
      expect(firstPage.items, hasLength(2));
      expect(firstPage.hasMore, isTrue);
      expect(secondPage.items, hasLength(2));
      expect(secondPage.hasMore, isTrue);
      expect(thirdPage.items, hasLength(1));
      expect(thirdPage.hasMore, isFalse);
      expect(
        {
          ...firstPage.items,
          ...secondPage.items,
          ...thirdPage.items,
        }.map((occurrence) => occurrence.id).toSet(),
        hasLength(5),
      );

      final filtered = await service.loadOccurrences(
        categoryId: 'infraestrutura',
        status: 'registrada',
      );
      expect(filtered.items, hasLength(2));
      expect(
        filtered.items.every((item) => item.categoryId == 'infraestrutura'),
        isTrue,
      );
    },
  );

  test('página denúncias pendentes ordenada e contagens agregadas', () async {
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('reports').doc('pending-1').set({
      'occurrenceId': 'occurrence-1',
      'reporterId': 'citizen-1',
      'motivo': 'Motivo da denúncia com tamanho suficiente.',
      'status': 'pendente',
      'criadoEm': Timestamp.fromDate(DateTime(2026, 1, 1)),
    });
    await firestore.collection('reports').doc('reviewed').set({
      'occurrenceId': 'occurrence-2',
      'reporterId': 'citizen-2',
      'motivo': 'Denúncia já analisada.',
      'status': 'analisada',
      'criadoEm': Timestamp.fromDate(DateTime(2026, 1, 2)),
    });
    await firestore.collection('occurrences').doc('visible').set({
      'visivel': true,
    });
    await firestore.collection('occurrences').doc('hidden').set({
      'visivel': false,
    });

    final service = InstitutionalPanelService(firestore: firestore);
    final page = await service.loadPendingReports();
    final counts = await service.loadCounts();

    expect(page.items, hasLength(1));
    expect(page.items.single.id, 'pending-1');
    expect(counts.visibleOccurrences, 1);
    expect(counts.pendingReports, 1);
  });

  test('cria e atualiza obra e interdição com campos do contrato', () async {
    final firestore = FakeFirebaseFirestore();
    final service = InstitutionalPanelService(firestore: firestore);

    await service.saveWork(
      actorId: 'manager-1',
      titulo: 'Reforma da praça',
      descricao: 'Reforma da praça central.',
      endereco: 'Centro',
      status: 'planejada',
      lat: -22.5,
      lng: -47.4,
      inicio: DateTime(2026, 2, 1),
      fim: DateTime(2026, 4, 1),
    );
    final workPage = await service.loadWorks();
    final work = workPage.items.single;
    expect(work.criadoPor, 'manager-1');
    expect(work.periodoInicio, DateTime(2026, 2, 1));

    await service.saveWork(
      id: work.id,
      actorId: 'manager-1',
      titulo: 'Reforma atualizada',
      descricao: 'Reforma da praça central.',
      endereco: 'Centro',
      status: 'em_andamento',
      lat: -22.5,
      lng: -47.4,
    );
    final updatedWork = (await service.loadWorks()).items.single;
    expect(updatedWork.titulo, 'Reforma atualizada');
    expect(updatedWork.criadoPor, 'manager-1');

    await service.saveRoadBlock(
      actorId: 'manager-1',
      titulo: 'Interdição parcial',
      descricao: 'Faixa da direita bloqueada.',
      status: 'ativa',
    );
    final blockPage = await service.loadRoadBlocks();
    expect(blockPage.items.single.temLocalizacao, isFalse);
    final blockDocument = await firestore
        .collection('road_blocks')
        .doc(blockPage.items.single.id)
        .get();
    expect(blockDocument.data()?['criadoPor'], 'manager-1');
    final block = blockPage.items.single;
    await service.saveRoadBlock(
      id: block.id,
      actorId: 'manager-1',
      titulo: 'Interdição atualizada',
      descricao: 'Trecho totalmente fechado.',
      status: 'encerrada',
      lat: -22.5,
      lng: -47.4,
    );
    final updatedBlock = (await service.loadRoadBlocks()).items.single;
    expect(updatedBlock.titulo, 'Interdição atualizada');
    expect(updatedBlock.temLocalizacao, isTrue);
    await expectLater(
      service.saveRoadBlock(
        actorId: 'manager-1',
        titulo: 'Interdição inválida',
        descricao: '',
        status: 'ativa',
        lat: -22.5,
      ),
      throwsArgumentError,
    );
  });
}
