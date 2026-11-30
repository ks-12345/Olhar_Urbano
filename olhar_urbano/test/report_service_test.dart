import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:olhar_urbano/services/report_service.dart';

void main() {
  test('cria denúncia com ID determinístico e motivo normalizado', () async {
    final firestore = FakeFirebaseFirestore();
    final reportId = await ReportService(firestore: firestore).createReport(
      occurrenceId: 'occurrence-1',
      reporterId: 'citizen-1',
      motivo: '  Conteúdo duplicado no mapa.  ',
    );

    expect(reportId, 'occurrence-1_citizen-1');
    final report = await firestore
        .collection('reports')
        .doc(reportId)
        .get();
    expect(report.data(), containsPair('motivo', 'Conteúdo duplicado no mapa.'));
    expect(report.data(), containsPair('status', 'pendente'));
  });

  test('bloqueia motivo inválido e denúncia repetida', () async {
    final firestore = FakeFirebaseFirestore();
    final service = ReportService(firestore: firestore);

    await expectLater(
      service.createReport(
        occurrenceId: 'occurrence-1',
        reporterId: 'citizen-1',
        motivo: 'curto',
      ),
      throwsArgumentError,
    );
    await service.createReport(
      occurrenceId: 'occurrence-1',
      reporterId: 'citizen-1',
      motivo: 'Motivo com tamanho válido.',
    );
    await expectLater(
      service.createReport(
        occurrenceId: 'occurrence-1',
        reporterId: 'citizen-1',
        motivo: 'Motivo de denúncia duplicada.',
      ),
      throwsStateError,
    );
  });
}
