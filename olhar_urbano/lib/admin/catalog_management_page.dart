import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/road_block_model.dart';
import '../models/work_model.dart';
import '../services/institutional_panel_service.dart';

class CatalogManagementPage extends StatelessWidget {
  const CatalogManagementPage({
    super.key,
    required this.service,
    required this.actorId,
  });

  final InstitutionalPanelService service;
  final String actorId;

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Gestão operacional',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
        ),
        const TabBar(
          tabs: [
            Tab(text: 'Obras', icon: Icon(Icons.construction_outlined)),
            Tab(text: 'Interdições', icon: Icon(Icons.block_outlined)),
          ],
        ),
        Expanded(
          child: TabBarView(
            children: [
              _WorksManagementTab(service: service, actorId: actorId),
              _RoadBlocksManagementTab(service: service, actorId: actorId),
            ],
          ),
        ),
      ],
    ),
  );
}

class _WorksManagementTab extends StatefulWidget {
  const _WorksManagementTab({required this.service, required this.actorId});

  final InstitutionalPanelService service;
  final String actorId;

  @override
  State<_WorksManagementTab> createState() => _WorksManagementTabState();
}

class _WorksManagementTabState extends State<_WorksManagementTab> {
  final List<DocumentSnapshot<Map<String, dynamic>>?> _cursors = [null];
  late Future<PanelPage<Work>> _page;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _page = _load();
  }

  Future<PanelPage<Work>> _load() => widget.service.loadWorks(
    after: _cursors.last,
  );

  void _reload() => setState(() {
    _cursors
      ..clear()
      ..add(null);
    _page = _load();
  });

  Future<void> _edit([Work? work]) async {
    final draft = await showDialog<_WorkDraft>(
      context: context,
      builder: (_) => _WorkEditor(work: work),
    );
    if (draft == null || !mounted) return;
    setState(() => _saving = true);
    try {
      await widget.service.saveWork(
        id: work?.id,
        actorId: widget.actorId,
        titulo: draft.title,
        descricao: draft.description,
        endereco: draft.address,
        status: draft.status,
        lat: draft.latitude,
        lng: draft.longitude,
        inicio: draft.start,
        fim: draft.end,
      );
      if (!mounted) return;
      _reload();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(work == null ? 'Obra criada.' : 'Obra atualizada.')),
      );
    } catch (error, stackTrace) {
      debugPrint('Falha ao salvar obra: $error\n$stackTrace');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível salvar a obra.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(20),
    child: Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton.icon(
            onPressed: _saving ? null : () => _edit(),
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.add),
            label: Text(_saving ? 'Salvando...' : 'Cadastrar obra'),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: FutureBuilder<PanelPage<Work>>(
            future: _page,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                debugPrint('Falha ao carregar obras: ${snapshot.error}');
                return _CatalogLoadError(onRetry: _reload);
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final page = snapshot.requireData;
              if (page.items.isEmpty) {
                return const Center(child: Text('Nenhuma obra cadastrada.'));
              }
              return Column(
                children: [
                  Expanded(
                    child: ListView.separated(
                      itemCount: page.items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final work = page.items[index];
                        return Card(
                          child: ListTile(
                            title: Text(work.titulo),
                            subtitle: Text(
                              '${work.status} · ${work.endereco}\n${work.descricao}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            isThreeLine: true,
                            trailing: IconButton(
                              tooltip: 'Editar obra',
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () => _edit(work),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  _CatalogPager(
                    pageNumber: _cursors.length,
                    hasPrevious: _cursors.length > 1,
                    hasNext: page.hasMore,
                    onPrevious: () => setState(() {
                      _cursors.removeLast();
                      _page = _load();
                    }),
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

class _RoadBlocksManagementTab extends StatefulWidget {
  const _RoadBlocksManagementTab({required this.service, required this.actorId});

  final InstitutionalPanelService service;
  final String actorId;

  @override
  State<_RoadBlocksManagementTab> createState() =>
      _RoadBlocksManagementTabState();
}

class _RoadBlocksManagementTabState extends State<_RoadBlocksManagementTab> {
  final List<DocumentSnapshot<Map<String, dynamic>>?> _cursors = [null];
  late Future<PanelPage<RoadBlock>> _page;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _page = _load();
  }

  Future<PanelPage<RoadBlock>> _load() => widget.service.loadRoadBlocks(
    after: _cursors.last,
  );

  void _reload() => setState(() {
    _cursors
      ..clear()
      ..add(null);
    _page = _load();
  });

  Future<void> _edit([RoadBlock? block]) async {
    final draft = await showDialog<_RoadBlockDraft>(
      context: context,
      builder: (_) => _RoadBlockEditor(block: block),
    );
    if (draft == null || !mounted) return;
    setState(() => _saving = true);
    try {
      await widget.service.saveRoadBlock(
        id: block?.id,
        actorId: widget.actorId,
        titulo: draft.title,
        descricao: draft.description,
        status: draft.status,
        lat: draft.latitude,
        lng: draft.longitude,
        inicio: draft.start,
        fim: draft.end,
      );
      if (!mounted) return;
      _reload();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(block == null ? 'Interdição criada.' : 'Interdição atualizada.'),
        ),
      );
    } catch (error, stackTrace) {
      debugPrint('Falha ao salvar interdição: $error\n$stackTrace');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível salvar a interdição.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(20),
    child: Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton.icon(
            onPressed: _saving ? null : () => _edit(),
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.add),
            label: Text(_saving ? 'Salvando...' : 'Cadastrar interdição'),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: FutureBuilder<PanelPage<RoadBlock>>(
            future: _page,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                debugPrint('Falha ao carregar interdições: ${snapshot.error}');
                return _CatalogLoadError(onRetry: _reload);
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final page = snapshot.requireData;
              if (page.items.isEmpty) {
                return const Center(child: Text('Nenhuma interdição cadastrada.'));
              }
              return Column(
                children: [
                  Expanded(
                    child: ListView.separated(
                      itemCount: page.items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final block = page.items[index];
                        return Card(
                          child: ListTile(
                            title: Text(block.titulo),
                            subtitle: Text(
                              '${block.status} · ${_periodLabel(block.inicio, block.fim)}\n'
                              '${block.descricao}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            isThreeLine: true,
                            trailing: IconButton(
                              tooltip: 'Editar interdição',
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () => _edit(block),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  _CatalogPager(
                    pageNumber: _cursors.length,
                    hasPrevious: _cursors.length > 1,
                    hasNext: page.hasMore,
                    onPrevious: () => setState(() {
                      _cursors.removeLast();
                      _page = _load();
                    }),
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

class _WorkDraft {
  const _WorkDraft({
    required this.title,
    required this.description,
    required this.address,
    required this.status,
    required this.latitude,
    required this.longitude,
    required this.start,
    required this.end,
  });

  final String title;
  final String description;
  final String address;
  final String status;
  final double latitude;
  final double longitude;
  final DateTime? start;
  final DateTime? end;
}

class _WorkEditor extends StatefulWidget {
  const _WorkEditor({this.work});

  final Work? work;

  @override
  State<_WorkEditor> createState() => _WorkEditorState();
}

class _WorkEditorState extends State<_WorkEditor> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.work?.titulo);
  late final _description = TextEditingController(text: widget.work?.descricao);
  late final _address = TextEditingController(text: widget.work?.endereco);
  late final _status = TextEditingController(text: widget.work?.status ?? 'planejada');
  late final _latitude = TextEditingController(
    text: widget.work?.lat.toString() ?? '',
  );
  late final _longitude = TextEditingController(
    text: widget.work?.lng.toString() ?? '',
  );
  late final _start = TextEditingController(text: _formatDate(widget.work?.periodoInicio));
  late final _end = TextEditingController(text: _formatDate(widget.work?.periodoFim));

  @override
  void dispose() {
    for (final controller in [
      _title,
      _description,
      _address,
      _status,
      _latitude,
      _longitude,
      _start,
      _end,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.work == null ? 'Cadastrar obra' : 'Editar obra'),
    content: SizedBox(
      width: 560,
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            children: [
              _field(_title, 'Título', maxLength: 160),
              _field(_description, 'Descrição', maxLength: 2000, maxLines: 4),
              _field(_address, 'Endereço'),
              _field(_status, 'Status'),
              Row(
                children: [
                  Expanded(child: _field(_latitude, 'Latitude', numeric: true)),
                  const SizedBox(width: 12),
                  Expanded(child: _field(_longitude, 'Longitude', numeric: true)),
                ],
              ),
              Row(
                children: [
                  Expanded(child: _field(_start, 'Início (AAAA-MM-DD)')),
                  const SizedBox(width: 12),
                  Expanded(child: _field(_end, 'Fim (AAAA-MM-DD)')),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed: _save,
        child: const Text('Salvar'),
      ),
    ],
  );

  Widget _field(
    TextEditingController controller,
    String label, {
    bool numeric = false,
    int maxLength = 1000,
    int maxLines = 1,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      key: ValueKey('work-${widget.work?.id ?? 'new'}-$label'),
      controller: controller,
      keyboardType: numeric ? const TextInputType.numberWithOptions(decimal: true) : null,
      maxLength: maxLength,
      maxLines: maxLines,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      validator: (value) {
        final text = value?.trim() ?? '';
        if (label == 'Título' || label == 'Descrição' || label == 'Status' ||
            label == 'Latitude' || label == 'Longitude') {
          if (text.isEmpty) return 'Campo obrigatório.';
        }
        if (numeric && double.tryParse(text) == null) {
          return 'Informe um número válido.';
        }
        if ((label == 'Início (AAAA-MM-DD)' || label == 'Fim (AAAA-MM-DD)') &&
            text.isNotEmpty &&
            DateTime.tryParse(text) == null) {
          return 'Use uma data válida no formato AAAA-MM-DD.';
        }
        return null;
      },
    ),
  );

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final start = _parseDate(_start.text);
    final end = _parseDate(_end.text);
    if (start != null && end != null && end.isBefore(start)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('A data final deve ser posterior à inicial.')),
      );
      return;
    }
    Navigator.pop(
      context,
      _WorkDraft(
        title: _title.text.trim(),
        description: _description.text.trim(),
        address: _address.text.trim(),
        status: _status.text.trim(),
        latitude: double.parse(_latitude.text),
        longitude: double.parse(_longitude.text),
        start: start,
        end: end,
      ),
    );
  }
}

class _RoadBlockDraft {
  const _RoadBlockDraft({
    required this.title,
    required this.description,
    required this.status,
    required this.latitude,
    required this.longitude,
    required this.start,
    required this.end,
  });

  final String title;
  final String description;
  final String status;
  final double? latitude;
  final double? longitude;
  final DateTime? start;
  final DateTime? end;
}

class _RoadBlockEditor extends StatefulWidget {
  const _RoadBlockEditor({this.block});

  final RoadBlock? block;

  @override
  State<_RoadBlockEditor> createState() => _RoadBlockEditorState();
}

class _RoadBlockEditorState extends State<_RoadBlockEditor> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.block?.titulo);
  late final _description = TextEditingController(text: widget.block?.descricao);
  late final _status = TextEditingController(text: widget.block?.status ?? 'ativa');
  late final _latitude = TextEditingController(text: widget.block?.lat?.toString() ?? '');
  late final _longitude = TextEditingController(text: widget.block?.lng?.toString() ?? '');
  late final _start = TextEditingController(text: _formatDate(widget.block?.inicio));
  late final _end = TextEditingController(text: _formatDate(widget.block?.fim));

  @override
  void dispose() {
    for (final controller in [
      _title,
      _description,
      _status,
      _latitude,
      _longitude,
      _start,
      _end,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.block == null ? 'Cadastrar interdição' : 'Editar interdição'),
    content: SizedBox(
      width: 560,
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            children: [
              _field(_title, 'Título', required: true, maxLength: 160),
              _field(_description, 'Descrição', maxLength: 2000, maxLines: 4),
              _field(_status, 'Status', required: true),
              Row(
                children: [
                  Expanded(child: _field(_latitude, 'Latitude', numeric: true)),
                  const SizedBox(width: 12),
                  Expanded(child: _field(_longitude, 'Longitude', numeric: true)),
                ],
              ),
              Row(
                children: [
                  Expanded(child: _field(_start, 'Início (AAAA-MM-DD)')),
                  const SizedBox(width: 12),
                  Expanded(child: _field(_end, 'Fim (AAAA-MM-DD)')),
                ],
              ),
              const Text(
                'Latitude e longitude são opcionais, mas devem ser informadas juntas.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(onPressed: _save, child: const Text('Salvar')),
    ],
  );

  Widget _field(
    TextEditingController controller,
    String label, {
    bool required = false,
    bool numeric = false,
    int maxLength = 2000,
    int maxLines = 1,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      key: ValueKey('road-block-${widget.block?.id ?? 'new'}-$label'),
      controller: controller,
      keyboardType: numeric ? const TextInputType.numberWithOptions(decimal: true) : null,
      maxLength: maxLength,
      maxLines: maxLines,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      validator: (value) {
        final text = value?.trim() ?? '';
        if (required && text.isEmpty) return 'Campo obrigatório.';
        if (numeric && text.isNotEmpty && double.tryParse(text) == null) {
          return 'Informe um número válido.';
        }
        if ((label == 'Início (AAAA-MM-DD)' || label == 'Fim (AAAA-MM-DD)') &&
            text.isNotEmpty &&
            DateTime.tryParse(text) == null) {
          return 'Use uma data válida no formato AAAA-MM-DD.';
        }
        return null;
      },
    ),
  );

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final latitudeText = _latitude.text.trim();
    final longitudeText = _longitude.text.trim();
    if (latitudeText.isNotEmpty != longitudeText.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe latitude e longitude juntas.')),
      );
      return;
    }
    final start = _parseDate(_start.text);
    final end = _parseDate(_end.text);
    if (start != null && end != null && end.isBefore(start)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('A data final deve ser posterior à inicial.')),
      );
      return;
    }
    Navigator.pop(
      context,
      _RoadBlockDraft(
        title: _title.text.trim(),
        description: _description.text.trim(),
        status: _status.text.trim(),
        latitude: latitudeText.isEmpty ? null : double.parse(latitudeText),
        longitude: longitudeText.isEmpty ? null : double.parse(longitudeText),
        start: start,
        end: end,
      ),
    );
  }
}

class _CatalogLoadError extends StatelessWidget {
  const _CatalogLoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('Não foi possível carregar os registros.'),
        const SizedBox(height: 12),
        FilledButton(onPressed: onRetry, child: const Text('Tentar novamente')),
      ],
    ),
  );
}

class _CatalogPager extends StatelessWidget {
  const _CatalogPager({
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
  Widget build(BuildContext context) => Wrap(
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
  );
}

String _periodLabel(DateTime? start, DateTime? end) =>
    '${start == null ? 'Sem início' : _formatDate(start)} — '
    '${end == null ? 'sem fim' : _formatDate(end)}';

String _formatDate(DateTime? date) =>
    date == null ? '' : date.toIso8601String().substring(0, 10);

DateTime? _parseDate(String value) =>
    value.trim().isEmpty ? null : DateTime.tryParse(value.trim());
