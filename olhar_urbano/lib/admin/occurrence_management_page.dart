import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/occurrence_model.dart';
import '../services/institutional_panel_service.dart';
import '../services/occurrence_moderation_service.dart';

class OccurrenceManagementPage extends StatefulWidget {
  const OccurrenceManagementPage({
    super.key,
    required this.panelService,
    required this.moderationService,
    required this.actorId,
  });

  final InstitutionalPanelService panelService;
  final OccurrenceModerationService moderationService;
  final String actorId;

  @override
  State<OccurrenceManagementPage> createState() =>
      _OccurrenceManagementPageState();
}

class _OccurrenceManagementPageState extends State<OccurrenceManagementPage> {
  String? _categoryId;
  String? _status;
  final List<DocumentSnapshot<Map<String, dynamic>>?> _cursors = [null];
  late Future<PanelPage<Occurrence>> _page;

  @override
  void initState() {
    super.initState();
    _page = _load();
  }

  Future<PanelPage<Occurrence>> _load() => widget.panelService.loadOccurrences(
    categoryId: _categoryId,
    status: _status,
    after: _cursors.last,
  );

  void _resetFilters() {
    setState(() {
      _categoryId = null;
      _status = null;
      _cursors
        ..clear()
        ..add(null);
      _page = _load();
    });
  }

  void _setFilters({String? categoryId, String? status}) {
    setState(() {
      _categoryId = categoryId;
      _status = status;
      _cursors
        ..clear()
        ..add(null);
      _page = _load();
    });
  }

  void _next(PanelPage<Occurrence> page) {
    if (!page.hasMore || page.lastDocument == null) return;
    setState(() {
      _cursors.add(page.lastDocument);
      _page = _load();
    });
  }

  void _previous() {
    if (_cursors.length <= 1) return;
    setState(() {
      _cursors.removeLast();
      _page = _load();
    });
  }

  void _reload() => setState(() {
    _page = _load();
  });

  @override
  Widget build(
    BuildContext context,
  ) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: widget.panelService.watchCategories(),
    builder: (context, categoriesSnapshot) {
      if (categoriesSnapshot.hasError) {
        debugPrint(
          'Falha ao carregar categorias do painel: ${categoriesSnapshot.error}',
        );
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Semantics(liveRegion: true, child: Text('Não foi possível carregar as categorias.')),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => setState(() {}),
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        );
      }
      if (!categoriesSnapshot.hasData) {
        return const Center(child: Semantics(liveRegion: true, label: 'Carregando categorias', child: CircularProgressIndicator()));
      }
      final categories = categoriesSnapshot.requireData.docs;
      final selectedCategory =
          _categoryId != null &&
              categories.any((category) => category.id == _categoryId)
          ? _categoryId
          : null;
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ocorrências',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 280,
                  child: DropdownButtonFormField<String?>(
                    key: ValueKey('category-filter-$selectedCategory'),
                    initialValue: selectedCategory,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Categoria'),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('Todas as categorias'),
                      ),
                      for (final category in categories)
                        DropdownMenuItem<String?>(
                          value: category.id,
                          child: Text(
                            category.data()['nome'] as String? ?? category.id,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (value) =>
                        _setFilters(categoryId: value, status: _status),
                  ),
                ),
                SizedBox(
                  width: 220,
                  child: DropdownButtonFormField<String?>(
                    key: ValueKey('status-filter-$_status'),
                    initialValue: _status,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: const [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text('Todos os status'),
                      ),
                      DropdownMenuItem(
                        value: 'registrada',
                        child: Text('Registrada'),
                      ),
                      DropdownMenuItem(
                        value: 'em_analise',
                        child: Text('Em análise'),
                      ),
                      DropdownMenuItem(
                        value: 'em_andamento',
                        child: Text('Em andamento'),
                      ),
                      DropdownMenuItem(
                        value: 'resolvida',
                        child: Text('Resolvida'),
                      ),
                    ],
                    onChanged: (value) =>
                        _setFilters(categoryId: _categoryId, status: value),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _resetFilters,
                  icon: const Icon(Icons.filter_alt_off),
                  label: const Text('Limpar filtros'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Filtros ativos: ${_activeFilters()}',
              semanticsLabel: 'Filtros ativos: ${_activeFilters()}',
            ),
            const SizedBox(height: 16),
            Expanded(
              child: FutureBuilder<PanelPage<Occurrence>>(
                future: _page,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    debugPrint(
                      'Falha ao carregar ocorrências: ${snapshot.error}',
                    );
                    return _LoadError(onRetry: _reload);
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: Semantics(liveRegion: true, label: 'Carregando ocorrencias do painel', child: CircularProgressIndicator()));
                  }
                  final page = snapshot.requireData;
                  if (page.items.isEmpty) {
                    return const Center(
                      child: Text(
                        'Nenhuma ocorrência encontrada com esses filtros.',
                      ),
                    );
                  }
                  return Column(
                    children: [
                      Expanded(
                        child: ListView.separated(
                          itemCount: page.items.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final occurrence = page.items[index];
                            return Card(
                              child: ListTile(
                                title: Text(
                                  occurrence.categoryName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                subtitle: Text(
                                  '${occurrence.descricao}\n'
                                  '${occurrence.bairro} · ${occurrence.status}'
                                  '${occurrence.visivel ? '' : ' · Oculta'}',
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                isThreeLine: true,
                                trailing: IconButton(
                                  tooltip: 'Abrir detalhes da ocorrência',
                                  icon: const Icon(Icons.open_in_new),
                                  onPressed: () => _openDetails(occurrence),
                                ),
                                onTap: () => _openDetails(occurrence),
                              ),
                            );
                          },
                        ),
                      ),
                      _Pager(
                        pageNumber: _cursors.length,
                        hasPrevious: _cursors.length > 1,
                        hasNext: page.hasMore,
                        onPrevious: _previous,
                        onNext: () => _next(page),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      );
    },
  );

  String _activeFilters() {
    final filters = <String>[
      if (_categoryId != null) 'categoria: $_categoryId',
      if (_status != null) 'status: $_status',
    ];
    return filters.isEmpty ? 'nenhum' : filters.join(' · ');
  }

  Future<void> _openDetails(Occurrence occurrence) async {
    await showDialog<void>(
      context: context,
      builder: (context) => _OccurrenceModerationDialog(
        occurrence: occurrence,
        service: widget.moderationService,
        actorId: widget.actorId,
        onChanged: _reload,
      ),
    );
  }
}

class _OccurrenceModerationDialog extends StatefulWidget {
  const _OccurrenceModerationDialog({
    required this.occurrence,
    required this.service,
    required this.actorId,
    required this.onChanged,
  });

  final Occurrence occurrence;
  final OccurrenceModerationService service;
  final String actorId;
  final VoidCallback onChanged;

  @override
  State<_OccurrenceModerationDialog> createState() =>
      _OccurrenceModerationDialogState();
}

class _OccurrenceModerationDialogState
    extends State<_OccurrenceModerationDialog> {
  late String _status = widget.occurrence.status;
  bool _saving = false;

  Future<void> _perform(
    Future<void> Function() action, {
    required String successMessage,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await action();
      if (!mounted) return;
      widget.onChanged();
      Navigator.pop(context);
      messenger.showSnackBar(SnackBar(content: Text(successMessage)));
    } catch (error, stackTrace) {
      debugPrint('Falha ao moderar ocorrência: $error\n$stackTrace');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível salvar a alteração.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.occurrence.categoryName),
    content: SizedBox(
      width: 560,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_saving) const LinearProgressIndicator(),
            if (_saving) const SizedBox(height: 12),
            Text(widget.occurrence.descricao),
            const SizedBox(height: 8),
            Text('Bairro: ${widget.occurrence.bairro}'),
            Text('Impacto: ${widget.occurrence.impacto ?? 'Não informado'}'),
            Text('Moderação: ${widget.occurrence.moderationStatus}'),
            Text(
              'Visibilidade: ${widget.occurrence.visivel ? 'pública' : 'oculta'}',
            ),
            if (widget.occurrence.photoUrl != null) ...[
              const SizedBox(height: 12),
              Image.network(
                widget.occurrence.photoUrl!,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, error, stackTrace) {
                  debugPrint('Falha ao carregar foto no painel: $error\n$stackTrace');
                  return const Text('Não foi possível carregar a foto.');
                },
              ),
            ],
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _status,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Status'),
              items: const [
                DropdownMenuItem(
                  value: 'registrada',
                  child: Text('Registrada'),
                ),
                DropdownMenuItem(
                  value: 'em_analise',
                  child: Text('Em análise'),
                ),
                DropdownMenuItem(
                  value: 'em_andamento',
                  child: Text('Em andamento'),
                ),
                DropdownMenuItem(value: 'resolvida', child: Text('Resolvida')),
              ],
              onChanged: _saving
                  ? null
                  : (value) {
                      if (value != null) setState(() => _status = value);
                    },
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (widget.occurrence.visivel)
                  OutlinedButton(
                    onPressed: _saving
                        ? null
                        : () => _perform(
                            () => widget.service.hide(
                              occurrenceId: widget.occurrence.id,
                              actorId: widget.actorId,
                            ),
                            successMessage: 'Ocorrência ocultada.',
                          ),
                    child: const Text('Ocultar'),
                  )
                else
                  OutlinedButton(
                    onPressed: _saving
                        ? null
                        : () => _perform(
                            () => widget.service.restore(
                              occurrenceId: widget.occurrence.id,
                              actorId: widget.actorId,
                            ),
                            successMessage: 'Ocorrência restaurada.',
                          ),
                    child: const Text('Restaurar'),
                  ),
                OutlinedButton(
                  onPressed: _saving
                      ? null
                      : () => _perform(
                          () => widget.service.markSpam(
                            occurrenceId: widget.occurrence.id,
                            actorId: widget.actorId,
                          ),
                          successMessage: 'Ocorrência marcada como spam.',
                        ),
                  child: const Text('Marcar spam'),
                ),
                OutlinedButton(
                  onPressed: _saving
                      ? null
                      : () => _perform(
                          () => widget.service.markDuplicate(
                            occurrenceId: widget.occurrence.id,
                            actorId: widget.actorId,
                          ),
                          successMessage:
                              'Ocorrência marcada como duplicidade.',
                        ),
                  child: const Text('Marcar duplicidade'),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: _saving ? null : () => Navigator.pop(context),
        child: const Text('Fechar'),
      ),
      FilledButton(
        onPressed: _saving || _status == widget.occurrence.status
            ? null
            : () => _perform(
                () => widget.service.updateStatus(
                  occurrenceId: widget.occurrence.id,
                  actorId: widget.actorId,
                  status: _status,
                ),
                successMessage: 'Status atualizado e autor notificado.',
              ),
        child: _saving
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text('Salvar status'),
      ),
    ],
  );
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Semantics(liveRegion: true, child: Text('Não foi possível carregar as ocorrências.')),
        const SizedBox(height: 12),
        FilledButton(onPressed: onRetry, child: const Text('Tentar novamente')),
      ],
    ),
  );
}

class _Pager extends StatelessWidget {
  const _Pager({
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
