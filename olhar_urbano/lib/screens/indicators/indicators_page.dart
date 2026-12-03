import 'package:flutter/material.dart';

import '../../services/public_indicators_service.dart';
import '../../theme/app_colors.dart';
import '../../utils/helpers.dart';

class PublicIndicatorsPage extends StatefulWidget {
  const PublicIndicatorsPage({
    super.key,
    required this.service,
  });

  final PublicIndicatorsService service;

  @override
  State<PublicIndicatorsPage> createState() => _PublicIndicatorsPageState();
}

class _PublicIndicatorsPageState extends State<PublicIndicatorsPage> {
  late Future<PublicIndicatorsData> _loadFuture;
  IndicatorPeriod _period = IndicatorPeriod.last30Days;

  @override
  void initState() {
    super.initState();
    _loadFuture = _load();
  }

  Future<PublicIndicatorsData> _load() async {
    try {
      return await widget.service.load();
    } catch (error, stackTrace) {
      debugPrint('Falha ao carregar indicadores públicos: $error\n$stackTrace');
      rethrow;
    }
  }

  void _reload() {
    setState(() => _loadFuture = _load());
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: FutureBuilder<PublicIndicatorsData>(
        future: _loadFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _ErrorState(onRetry: _reload);
          }
          if (!snapshot.hasData) {
            return const Center(child: Semantics(liveRegion: true, label: 'Carregando indicadores publicos', child: CircularProgressIndicator()));
          }

          final data = snapshot.data!;
          final startAt = _period.startAt(data.generatedAt);
          final records = data.records.where(
            (record) =>
                startAt == null && _period == IndicatorPeriod.all ||
                !record.createdAt.isBefore(startAt!),
          );
          final categories = _countBy(records, (record) => record.categoryId);
          final statuses = _countBy(records, (record) => record.status);
          final neighborhoods = _countBy(
            records,
            (record) {
              final neighborhood = record.bairro.trim();
              return neighborhood.isEmpty ? 'Não informado' : neighborhood;
            },
          );

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Icon(
                Icons.query_stats,
                size: 44,
                color: AppColors.primary,
              ),
              const SizedBox(height: 12),
              const Text(
                'Indicadores públicos',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.dark,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Resumo de ocorrências visíveis, sem dados pessoais.',
                style: TextStyle(color: AppColors.text),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<IndicatorPeriod>(
                initialValue: _period,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Período',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final period in IndicatorPeriod.values)
                    DropdownMenuItem(
                      value: period,
                      child: Text(period.label),
                    ),
                ],
                onChanged: (period) {
                  if (period != null) setState(() => _period = period);
                },
              ),
              const SizedBox(height: 16),
              _TotalCard(
                total: data.periodTotals[_period] ?? 0,
                period: _period.label,
              ),
              const SizedBox(height: 20),
              if (records.isEmpty)
                const MensagemCentral(
                  icone: Icons.search_off,
                  titulo: 'Nenhuma ocorrência encontrada neste período',
                )
              else ...[
                _IndicatorSection(
                  title: 'Por categoria',
                  counts: categories,
                  labelFor: rotuloCategoria,
                  iconFor: iconeCategoria,
                ),
                _IndicatorSection(
                  title: 'Por status',
                  counts: statuses,
                  labelFor: rotuloStatus,
                  iconFor: (_) => Icons.flag_outlined,
                ),
                _IndicatorSection(
                  title: 'Por bairro',
                  counts: neighborhoods,
                  labelFor: (value) => value,
                  iconFor: (_) => Icons.location_city_outlined,
                ),
              ],
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _reload,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Atualizar indicadores'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Map<String, int> _countBy(
    Iterable<PublicIndicatorRecord> records,
    String Function(PublicIndicatorRecord) valueOf,
  ) {
    final counts = <String, int>{};
    for (final record in records) {
      final value = valueOf(record);
      counts.update(value, (count) => count + 1, ifAbsent: () => 1);
    }
    return counts;
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.total, required this.period});

  final int total;
  final String period;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.primary,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 16,
          runSpacing: 8,
          children: [
            const Icon(Icons.assessment_outlined, color: Colors.white, size: 36),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$total',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'ocorrências visíveis · $period',
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _IndicatorSection extends StatelessWidget {
  const _IndicatorSection({
    required this.title,
    required this.counts,
    required this.labelFor,
    required this.iconFor,
  });

  final String title;
  final Map<String, int> counts;
  final String Function(String) labelFor;
  final IconData Function(String) iconFor;

  @override
  Widget build(BuildContext context) {
    final entries = counts.entries.toList()
      ..sort((a, b) {
        final byCount = b.value.compareTo(a.value);
        return byCount == 0 ? labelFor(a.key).compareTo(labelFor(b.key)) : byCount;
      });

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 8),
            for (final entry in entries)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(iconFor(entry.key), color: AppColors.primary),
                title: Text(labelFor(entry.key)),
                trailing: Text(
                  '${entry.value}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const MensagemCentral(
              icone: Icons.cloud_off,
              titulo: 'Não foi possível carregar os indicadores',
              detalhe: 'Verifique sua conexão e tente novamente.',
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}
