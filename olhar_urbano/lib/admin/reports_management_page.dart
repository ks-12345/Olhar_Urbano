import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/report_model.dart';
import '../services/institutional_panel_service.dart';
import '../services/occurrence_moderation_service.dart';

class ReportsManagementPage extends StatefulWidget {
  const ReportsManagementPage({
    super.key,
    required this.panelService,
    required this.moderationService,
  });

  final InstitutionalPanelService panelService;
  final OccurrenceModerationService moderationService;

  @override
  State<ReportsManagementPage> createState() => _ReportsManagementPageState();
}

class _ReportsManagementPageState extends State<ReportsManagementPage> {
  final List<DocumentSnapshot<Map<String, dynamic>>?> _cursors = [null];
  late Future<PanelPage<OccurrenceReport>> _page;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _page = _load();
  }

  Future<PanelPage<OccurrenceReport>> _load() =>
      widget.panelService.loadPendingReports(after: _cursors.last);

  void _reload() => setState(() {
    _cursors
      ..clear()
      ..add(null);
    _page = _load();
  });

  Future<void> _review(OccurrenceReport report, String status) async {
    setState(() => _saving = true);
    try {
      await widget.moderationService.markReportReviewed(
        reportId: report.id,
        status: status,
      );
      if (!mounted) return;
      _reload();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            status == 'analisada'
                ? 'Denúncia marcada como analisada.'
                : 'Denúncia descartada.',
          ),
        ),
      );
    } catch (error, stackTrace) {
      debugPrint('Falha ao atualizar denúncia: $error\n$stackTrace');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível atualizar a denúncia.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Fila de denúncias', style: Theme.of(context).textTheme.headlineMedium),
        if (_saving) const LinearProgressIndicator(),
        const SizedBox(height: 16),
        Expanded(
          child: FutureBuilder<PanelPage<OccurrenceReport>>(
            future: _page,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                debugPrint('Falha ao carregar denúncias: ${snapshot.error}');
                return _ReportLoadError(onRetry: _reload);
              }
              if (!snapshot.hasData) {
                return const Center(child: Semantics(liveRegion: true, label: 'Carregando denuncias', child: CircularProgressIndicator()));
              }
              final page = snapshot.requireData;
              if (page.items.isEmpty) {
                return const Center(child: Text('Não há denúncias pendentes.'));
              }
              return Column(
                children: [
                  Expanded(
                    child: ListView.separated(
                      itemCount: page.items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final report = page.items[index];
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Ocorrência ${report.occurrenceId}',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 6),
                                Text(report.motivo),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    OutlinedButton(
                                      onPressed: _saving
                                          ? null
                                          : () => _review(report, 'analisada'),
                                      child: const Text('Marcar analisada'),
                                    ),
                                    OutlinedButton(
                                      onPressed: _saving
                                          ? null
                                          : () => _review(report, 'descartada'),
                                      child: const Text('Descartar denúncia'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  _ReportPager(
                    pageNumber: _cursors.length,
                    hasPrevious: _cursors.length > 1,
                    hasNext: page.hasMore,
                    onPrevious: () {
                      setState(() {
                        _cursors.removeLast();
                        _page = _load();
                      });
                    },
                    onNext: () {
                      if (page.lastDocument == null) return;
                      setState(() {
                        _cursors.add(page.lastDocument);
                        _page = _load();
                      });
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ],
    ),
  );
}

class _ReportLoadError extends StatelessWidget {
  const _ReportLoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Semantics(liveRegion: true, child: Text('Não foi possível carregar as denúncias.')),
        const SizedBox(height: 12),
        FilledButton(onPressed: onRetry, child: const Text('Tentar novamente')),
      ],
    ),
  );
}

class _ReportPager extends StatelessWidget {
  const _ReportPager({
    required this.pageNumber,
    required this.hasPrevious,
    required this.hasNext,
    required this.onPrevious,
    required this.onNext,
  });

  final int pageNumber;
  final bool hasPrevious;
  final bool hasNext;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      children: [
        OutlinedButton(
          onPressed: hasPrevious ? onPrevious : null,
          child: const Text('Anterior'),
        ),
        Text('Página $pageNumber'),
        OutlinedButton(
          onPressed: hasNext ? onNext : null,
          child: const Text('Próxima'),
        ),
      ],
    ),
  );
}
