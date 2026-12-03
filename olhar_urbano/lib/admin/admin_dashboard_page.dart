import 'package:flutter/material.dart';

import '../services/institutional_panel_service.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key, required this.service});

  final InstitutionalPanelService service;

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  late Future<PanelCounts> _counts;

  @override
  void initState() {
    super.initState();
    _counts = widget.service.loadCounts();
  }

  void _reload() => setState(() {
    _counts = widget.service.loadCounts();
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: FutureBuilder<PanelCounts>(
      future: _counts,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          debugPrint('Falha ao carregar o painel: ${snapshot.error}');
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Semantics(liveRegion: true, child: Text('Não foi possível carregar os indicadores.')),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _reload,
                  child: const Text('Tentar novamente'),
                ),
              ],
            ),
          );
        }
        if (!snapshot.hasData) {
          return Center(
            child: Semantics(
              liveRegion: true,
              label: 'Carregando indicadores do painel',
              child: CircularProgressIndicator(),
            ),
          );
        }
        final counts = snapshot.requireData;
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Visão geral',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Resumo operacional. Indicadores públicos detalhados estão '
                'disponíveis na seção Indicadores.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = (constraints.maxWidth / 250).floor().clamp(
                    1,
                    4,
                  );
                  return GridView.count(
                    crossAxisCount: columns,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.6,
                    children: [
                      _CountCard(
                        label: 'Ocorrências visíveis',
                        count: counts.visibleOccurrences,
                        icon: Icons.report_problem_outlined,
                      ),
                      _CountCard(
                        label: 'Denúncias pendentes',
                        count: counts.pendingReports,
                        icon: Icons.flag_outlined,
                      ),
                      _CountCard(
                        label: 'Obras',
                        count: counts.works,
                        icon: Icons.construction_outlined,
                      ),
                      _CountCard(
                        label: 'Interdições',
                        count: counts.roadBlocks,
                        icon: Icons.block_outlined,
                      ),
                    ],
                  );
                },
              ),
              if (counts.visibleOccurrences == 0 &&
                  counts.pendingReports == 0 &&
                  counts.works == 0 &&
                  counts.roadBlocks == 0) ...[
                const SizedBox(height: 20),
                const Text('Ainda não há registros para exibir.'),
              ],
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: _reload,
                icon: const Icon(Icons.refresh),
                label: const Text('Atualizar'),
              ),
            ],
          ),
        );
      },
    ),
  );
}

class _CountCard extends StatelessWidget {
  const _CountCard({
    required this.label,
    required this.count,
    required this.icon,
  });

  final String label;
  final int count;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Icon(icon, size: 32),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
