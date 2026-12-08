import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/occurrence_model.dart';
import '../services/admin_service.dart';
import '../utils/helpers.dart';
import '../utils/occurrence_filters.dart';

class AdminPanelPage extends StatelessWidget {
  const AdminPanelPage({super.key, required this.service, required this.admin});

  final AdminService service;
  final User admin;

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 3,
    child: Column(
      children: [
        const Material(
          child: TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Ocorrências'),
              Tab(text: 'Usuários'),
              Tab(text: 'Histórico'),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            children: [
              AdminOccurrencesPage(service: service),
              AdminUsersPage(service: service, admin: admin),
              AdminAuditPage(service: service),
            ],
          ),
        ),
      ],
    ),
  );
}

class AdminOccurrencesPage extends StatefulWidget {
  const AdminOccurrencesPage({super.key, required this.service});

  final AdminService service;

  @override
  State<AdminOccurrencesPage> createState() => _AdminOccurrencesPageState();
}

class _AdminOccurrencesPageState extends State<AdminOccurrencesPage> {
  final _neighborhoodController = TextEditingController();
  String? _categoryId;
  String? _status;
  PeriodFilter _period = PeriodFilter.all;

  @override
  void dispose() {
    _neighborhoodController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: _AdminWidth(
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: widget.service.watchOccurrences(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            debugPrint(
              'Falha ao carregar ocorrências administrativas: ${snapshot.error}',
            );
            return _LoadFailure(onRetry: () => setState(() {}));
          }
          if (!snapshot.hasData) {
            return const _Loading(label: 'Carregando ocorrências');
          }

          final all = snapshot.requireData.docs
              .map(Occurrence.fromDoc)
              .toList(growable: false);
          final filters = OccurrenceFilters(
            categoryId: _categoryId,
            status: _status,
            bairro: _neighborhoodController.text,
            period: _period,
          );
          final occurrences = filters.apply(all);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Gerenciar ocorrências',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                children: [
                  SizedBox(
                    width: 220,
                    child: DropdownButtonFormField<String?>(
                      initialValue: _categoryId,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Categoria'),
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('Todas'),
                        ),
                        for (final id in const [
                          'acessibilidade',
                          'infraestrutura',
                          'seguranca_risco',
                          'pontos_positivos',
                          'obras_interdicoes',
                        ])
                          DropdownMenuItem(
                            value: id,
                            child: Text(rotuloCategoria(id)),
                          ),
                      ],
                      onChanged: (value) => setState(() => _categoryId = value),
                    ),
                  ),
                  SizedBox(
                    width: 220,
                    child: DropdownButtonFormField<String?>(
                      initialValue: _status,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('Todos'),
                        ),
                        for (final status in AdminService.statuses)
                          DropdownMenuItem(
                            value: status,
                            child: Text(rotuloStatus(status)),
                          ),
                      ],
                      onChanged: (value) => setState(() => _status = value),
                    ),
                  ),
                  SizedBox(
                    width: 190,
                    child: DropdownButtonFormField<PeriodFilter>(
                      initialValue: _period,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Período'),
                      items: const [
                        DropdownMenuItem(
                          value: PeriodFilter.all,
                          child: Text('Todo o período'),
                        ),
                        DropdownMenuItem(
                          value: PeriodFilter.last7Days,
                          child: Text('Últimos 7 dias'),
                        ),
                        DropdownMenuItem(
                          value: PeriodFilter.last30Days,
                          child: Text('Últimos 30 dias'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) setState(() => _period = value);
                      },
                    ),
                  ),
                  SizedBox(
                    width: 220,
                    child: TextField(
                      controller: _neighborhoodController,
                      decoration: InputDecoration(
                        labelText: 'Bairro',
                        suffixIcon: IconButton(
                          tooltip: 'Aplicar busca por bairro',
                          onPressed: () => setState(() {}),
                          icon: const Icon(Icons.search),
                        ),
                      ),
                      onSubmitted: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                '${occurrences.length} ocorrência(s) · incluindo registros ocultos',
                semanticsLabel:
                    'Encontradas ${occurrences.length} ocorrências, incluindo registros ocultos',
              ),
              const SizedBox(height: 8),
              Expanded(
                child: occurrences.isEmpty
                    ? const MensagemCentral(
                        icone: Icons.search_off,
                        titulo: 'Nenhuma ocorrência encontrada',
                      )
                    : ListView.separated(
                        itemCount: occurrences.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) => _OccurrenceCard(
                          occurrence: occurrences[index],
                          onStatus: () => _changeStatus(occurrences[index]),
                          onEdit: () => _edit(occurrences[index]),
                          onVisibility: () => _visibility(occurrences[index]),
                          onSoftDelete: () => _softDelete(occurrences[index]),
                          onPermanentDelete: () =>
                              _permanentDelete(occurrences[index]),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    ),
  );

  Future<void> _changeStatus(Occurrence occurrence) async {
    String status = AdminService.statuses.contains(occurrence.status)
        ? occurrence.status
        : 'registrada';
    final formKey = GlobalKey<FormState>();
    final justification = TextEditingController();
    final result = await showDialog<(String, String?)>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Alterar status'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: status,
                  decoration: const InputDecoration(labelText: 'Novo status'),
                  items: [
                    for (final option in AdminService.statuses)
                      DropdownMenuItem(
                        value: option,
                        child: Text(rotuloStatus(option)),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) setDialogState(() => status = value);
                  },
                ),
                if (status == 'rejeitada' || status == 'duplicada') ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: justification,
                    maxLines: 3,
                    maxLength: 500,
                    decoration: const InputDecoration(
                      labelText: 'Justificativa obrigatória',
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Informe uma justificativa.'
                        : null,
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.pop(dialogContext, (
                    status,
                    justification.text.trim(),
                  ));
                }
              },
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
    justification.dispose();
    if (result == null || !mounted) return;
    await _run(
      () => widget.service.updateOccurrenceStatus(
        occurrenceId: occurrence.id,
        status: result.$1,
        justification: result.$2,
      ),
      'Status atualizado e autor notificado.',
    );
  }

  Future<void> _edit(Occurrence occurrence) async {
    final formKey = GlobalKey<FormState>();
    final description = TextEditingController(text: occurrence.descricao);
    final neighborhood = TextEditingController(text: occurrence.bairro);
    const categories = {
      'acessibilidade',
      'infraestrutura',
      'seguranca_risco',
      'pontos_positivos',
      'obras_interdicoes',
    };
    var category = categories.contains(occurrence.categoryId)
        ? occurrence.categoryId
        : 'infraestrutura';
    var impact = const {'baixo', 'medio', 'alto'}.contains(occurrence.impacto)
        ? occurrence.impacto!
        : 'medio';
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Corrigir ocorrência'),
          content: SizedBox(
            width: 460,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: description,
                      maxLines: 4,
                      maxLength: 2000,
                      decoration: const InputDecoration(labelText: 'Descrição'),
                      validator: (value) {
                        final length = value?.trim().length ?? 0;
                        return length < 10 || length > 2000
                            ? 'Use de 10 a 2000 caracteres.'
                            : null;
                      },
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: category,
                      decoration: const InputDecoration(labelText: 'Categoria'),
                      items: [
                        for (final id in const [
                          'acessibilidade',
                          'infraestrutura',
                          'seguranca_risco',
                          'pontos_positivos',
                          'obras_interdicoes',
                        ])
                          DropdownMenuItem(
                            value: id,
                            child: Text(rotuloCategoria(id)),
                          ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => category = value);
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: neighborhood,
                      maxLength: 120,
                      decoration: const InputDecoration(labelText: 'Bairro'),
                      validator: (value) {
                        final length = value?.trim().length ?? 0;
                        return length < 2 || length > 120
                            ? 'Informe um bairro com até 120 caracteres.'
                            : null;
                      },
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue:
                          const {'baixo', 'medio', 'alto'}.contains(impact)
                          ? impact
                          : 'medio',
                      decoration: const InputDecoration(labelText: 'Impacto'),
                      items: const [
                        DropdownMenuItem(value: 'baixo', child: Text('Baixo')),
                        DropdownMenuItem(value: 'medio', child: Text('Médio')),
                        DropdownMenuItem(value: 'alto', child: Text('Alto')),
                      ],
                      onChanged: (value) {
                        if (value != null) setDialogState(() => impact = value);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Salvar alterações'),
            ),
          ],
        ),
      ),
    );
    if (result != true || !mounted) {
      description.dispose();
      neighborhood.dispose();
      return;
    }
    await _run(
      () => widget.service.editOccurrence(
        occurrenceId: occurrence.id,
        descricao: description.text,
        categoryId: category,
        bairro: neighborhood.text,
        impacto: impact,
      ),
      'Dados da ocorrência atualizados.',
    );
    description.dispose();
    neighborhood.dispose();
  }

  Future<void> _visibility(Occurrence occurrence) async {
    final visible = !occurrence.visivel;
    if (!await _confirm(
      title: visible ? 'Exibir ocorrência?' : 'Ocultar ocorrência?',
      message: visible
          ? 'A ocorrência voltará a aparecer nas telas públicas.'
          : 'A ocorrência deixará de aparecer nas telas públicas.',
    )) {
      return;
    }
    await _run(
      () => widget.service.setOccurrenceVisibility(
        occurrenceId: occurrence.id,
        visible: visible,
      ),
      visible ? 'Ocorrência exibida.' : 'Ocorrência ocultada.',
    );
  }

  Future<void> _softDelete(Occurrence occurrence) async {
    if (!await _confirm(
      title: 'Excluir ocorrência?',
      message:
          'Ela será ocultada e marcada como excluída; poderá ser recuperada.',
    )) {
      return;
    }
    await _run(
      () => widget.service.softDeleteOccurrence(occurrence.id),
      'Ocorrência excluída logicamente.',
    );
  }

  Future<void> _permanentDelete(Occurrence occurrence) async {
    if (!await _confirm(
      title: 'Primeira confirmação',
      message: 'A exclusão definitiva não poderá ser desfeita.',
      confirmLabel: 'Continuar',
    )) {
      return;
    }
    if (!mounted ||
        !await _confirm(
          title: 'Confirmação final',
          message: 'Apagar definitivamente esta ocorrência e sua imagem no Firebase Storage?',
          confirmLabel: 'Apagar definitivamente',
        )) {
      return;
    }
    await _run(
      () => widget.service.permanentlyDeleteOccurrence(occurrence.id),
      'Ocorrência apagada definitivamente.',
    );
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    String confirmLabel = 'Confirmar',
  }) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(confirmLabel),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _run(Future<void> Function() action, String success) async {
    try {
      await action();
      if (!mounted) return;
      _message(success);
    } catch (error, stackTrace) {
      debugPrint('Falha na ação administrativa: $error\n$stackTrace');
      if (!mounted) return;
      _message('Não foi possível concluir a ação: $error');
    }
  }

  void _message(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
}

class AdminUsersPage extends StatefulWidget {
  const AdminUsersPage({super.key, required this.service, required this.admin});

  final AdminService service;
  final User admin;

  @override
  State<AdminUsersPage> createState() => _AdminUsersPageState();
}

class _AdminUsersPageState extends State<AdminUsersPage> {
  final _searchController = TextEditingController();
  String _search = '';
  bool _userActionLoading = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: _AdminWidth(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Gerenciar usuários',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              labelText: 'Buscar por nome ou e-mail',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (value) =>
                setState(() => _search = value.trim().toLowerCase()),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: widget.service.watchUsers(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  debugPrint('Falha ao carregar usuários: ${snapshot.error}');
                  return _LoadFailure(onRetry: () => setState(() {}));
                }
                if (!snapshot.hasData) {
                  return const _Loading(label: 'Carregando usuários');
                }
                final users = snapshot.requireData.docs.where((document) {
                  final data = document.data();
                  return (data['nome'] as String? ?? '').toLowerCase().contains(
                        _search,
                      ) ||
                      (data['email'] as String? ?? '').toLowerCase().contains(
                        _search,
                      );
                }).toList();
                if (users.isEmpty) {
                  return const MensagemCentral(
                    icone: Icons.person_search_outlined,
                    titulo: 'Nenhum usuário encontrado',
                  );
                }
                return ListView.separated(
                  itemCount: users.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final document = users[index];
                    final data = document.data();
                    final blocked = data['bloqueado'] == true;
                    final role = document.id == widget.admin.uid
                        ? 'admin'
                        : data['role'] as String? ?? 'citizen';
                    return Card(
                      child: ListTile(
                        title: Text(data['nome'] as String? ?? 'Sem nome'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(data['email'] as String? ?? 'Sem e-mail'),
                            const SizedBox(height: 4),
                            Wrap(spacing: 6, children: [
                              Chip(label: Text(_roleLabel(role))),
                              if (blocked) const Chip(label: Text('Bloqueado')),
                            ]),
                          ],
                        ),
                        trailing: IconButton(
                          tooltip: 'Ver detalhes e ações do usuário',
                          icon: const Icon(Icons.more_vert),
                          onPressed: () => _details(document),
                        ),
                        onTap: () => _details(document),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    ),
  );

  Future<void> _details(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) async {
    final data = document.data();
    final occurrenceFuture = widget.service.occurrencesForUser(document.id);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(data['nome'] as String? ?? 'Usuário'),
          content: SizedBox(
            width: 520,
            child: FutureBuilder<List<QueryDocumentSnapshot<Map<String, dynamic>>>>(
              future: occurrenceFuture,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Text(
                    'Não foi possível carregar as ocorrências.',
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final occurrences = snapshot.requireData;
                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('E-mail: ${data['email'] ?? '—'}'),
                      Text(
                        'Cadastro: ${formatarData(lerData(data['criadoEm']))}',
                      ),
                      Semantics(
                        label: 'Papel atual: ${_roleLabel(document.id == widget.admin.uid ? 'admin' : data['role'] as String? ?? 'citizen')}',
                        child: Chip(label: Text(_roleLabel(document.id == widget.admin.uid ? 'admin' : data['role'] as String? ?? 'citizen'))),
                      ),
                      if (document.id == widget.admin.uid)
                        const Text('Você não pode alterar o próprio papel.'),
                      Text('Ocorrências: ${occurrences.length}'),
                      const Divider(),
                      if (occurrences.isEmpty)
                        const Text('Este usuário não possui ocorrências.')
                      else
                        ...occurrences.map((item) {
                          final occurrence = Occurrence.fromDoc(item);
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(occurrence.categoryName),
                            subtitle: Text(
                              '${rotuloStatus(occurrence.status)} · ${occurrence.bairro}',
                            ),
                          );
                        }),
                    ],
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Fechar'),
            ),
            TextButton(
              onPressed: document.id == widget.admin.uid || _userActionLoading
                  ? null
                  : () async {
                      final currentRole = data['role'] as String? ?? 'citizen';
                      final nextRole = await showDialog<String>(
                        context: dialogContext,
                        builder: (context) => _RoleChangeDialog(
                          initialRole: currentRole,
                        ),
                      );
                      if (nextRole == null || !dialogContext.mounted) return;
                      final succeeded = await _runUserAction(
                        () => widget.service.setUserRole(
                          userId: document.id,
                          role: nextRole,
                        ),
                        'Papel atualizado para ${_roleLabel(nextRole)}.',
                      );
                      if (succeeded && dialogContext.mounted) {
                        Navigator.pop(dialogContext);
                      }
                    },
              child: Tooltip(
                message: document.id == widget.admin.uid
                    ? 'Você não pode alterar o próprio papel.'
                    : 'Alterar papel do usuário',
                child: Text(_userActionLoading ? 'Salvando…' : 'Alterar papel'),
              ),
            ),
            if (document.id != widget.admin.uid)
              TextButton(
                onPressed: () async {
                  final name = TextEditingController(
                    text: data['nome'] as String? ?? '',
                  );
                  final result = await showDialog<String>(
                    context: dialogContext,
                    builder: (context) => AlertDialog(
                      title: const Text('Editar nome'),
                      content: TextField(
                        controller: name,
                        maxLength: 120,
                        decoration: const InputDecoration(labelText: 'Nome'),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancelar'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(context, name.text),
                          child: const Text('Salvar'),
                        ),
                      ],
                    ),
                  );
                  name.dispose();
                  if (result == null || !mounted) return;
                  await _runUserAction(
                    () => widget.service.renameUser(
                      userId: document.id,
                      name: result,
                    ),
                    'Nome atualizado.',
                  );
                  if (context.mounted) Navigator.pop(dialogContext);
                },
                child: const Text('Editar nome'),
              ),
            if (document.id != widget.admin.uid)
              TextButton(
                onPressed: () async {
                  final nextBlocked = data['bloqueado'] != true;
                  if (!await _confirmUserAction(
                    nextBlocked
                        ? 'Bloquear este usuário?'
                        : 'Desbloquear este usuário?',
                  )) {
                    return;
                  }
                  await _runUserAction(
                    () => widget.service.setUserBlocked(
                      userId: document.id,
                      blocked: nextBlocked,
                    ),
                    nextBlocked
                        ? 'Usuário bloqueado.'
                        : 'Usuário desbloqueado.',
                  );
                  setDialogState(() {});
                  if (context.mounted) Navigator.pop(dialogContext);
                },
                child: Text(
                  data['bloqueado'] == true ? 'Desbloquear' : 'Bloquear',
                ),
              ),
            if (document.id != widget.admin.uid)
              TextButton(
                onPressed: () async {
                  if (!await _confirmUserAction(
                    'Apagar os dados deste usuário do Firestore?',
                  )) {
                    return;
                  }
                  if (!context.mounted ||
                      !await _confirmUserAction(
                        'Confirmação final: a ação não poderá ser desfeita.',
                      )) {
                    return;
                  }
                  await _runUserAction(
                    () => widget.service.deleteUserFirestoreData(document.id),
                    'Dados do usuário apagados do Firestore.',
                  );
                  if (context.mounted) Navigator.pop(dialogContext);
                },
                child: const Text('Apagar dados'),
              ),
          ],
        ),
      ),
    );
  }

  Future<bool> _confirmUserAction(String message) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Confirmar ação'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Confirmar'),
            ),
          ],
        ),
      ) ??
      false;

  Future<bool> _runUserAction(
    Future<void> Function() action,
    String success,
  ) async {
    if (mounted) setState(() => _userActionLoading = true);
    try {
      await action();
      if (!mounted) return true;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(success)));
      return true;
    } catch (error, stackTrace) {
      debugPrint('Falha na ação sobre o usuário: $error\n$stackTrace');
      if (!mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível concluir a ação: $error')),
      );
      return false;
    } finally {
      if (mounted) setState(() => _userActionLoading = false);
    }
  }
}

String _roleLabel(String role) => role == 'admin' ? 'Administrador' : 'Cidadão';

class _RoleChangeDialog extends StatefulWidget {
  const _RoleChangeDialog({required this.initialRole});
  final String initialRole;

  @override
  State<_RoleChangeDialog> createState() => _RoleChangeDialogState();
}

class _RoleChangeDialogState extends State<_RoleChangeDialog> {
  late String _role = widget.initialRole;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Alterar papel'),
    content: SizedBox(
      width: 480,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        DropdownButtonFormField<String>(
          initialValue: _role,
          decoration: const InputDecoration(labelText: 'Papel'),
          items: const [
            DropdownMenuItem(value: 'citizen', child: Text('Cidadão')),
            DropdownMenuItem(value: 'admin', child: Text('Administrador')),
          ],
          onChanged: (value) { if (value != null) setState(() => _role = value); },
        ),
        const Padding(
          padding: EdgeInsets.only(top: 16),
          child: Text('Confirme a mudança de papel. Um administrador pode ver e alterar ocorrências e usuários, mudar status, apagar dados e promover outros administradores.'),
        ),
      ]),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
      FilledButton(
        onPressed: _role == widget.initialRole
            ? null
            : () => Navigator.pop(context, _role),
        child: const Text('Confirmar'),
      ),
    ],
  );
}

class AdminAuditPage extends StatefulWidget {
  const AdminAuditPage({super.key, required this.service});

  final AdminService service;

  @override
  State<AdminAuditPage> createState() => _AdminAuditPageState();
}

class _AdminAuditPageState extends State<AdminAuditPage> {
  @override
  Widget build(BuildContext context) => Scaffold(
    body: _AdminWidth(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Histórico de ações',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: widget.service.watchAuditoria(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  debugPrint('Falha ao carregar auditoria: ${snapshot.error}');
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Semantics(
                          liveRegion: true,
                          child: Text('Não foi possível carregar o histórico.'),
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: () => setState(() {}),
                          child: const Text('Tentar novamente'),
                        ),
                      ],
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return const _Loading(label: 'Carregando histórico');
                }
                final entries = snapshot.requireData.docs;
                if (entries.isEmpty) {
                  return const MensagemCentral(
                    icone: Icons.history,
                    titulo: 'Ainda não há ações registradas',
                  );
                }
                return ListView.separated(
                  itemCount: entries.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final data = entries[index].data();
                    final adminEmail = data['adminEmail'] as String? ?? '';
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.history),
                        title: Text(_auditTitle(data)),
                        subtitle: Text(
                          '${data['alvoTipo'] ?? '—'}: ${data['alvoId'] ?? '—'}\n'
                          '${adminEmail.isEmpty ? data['adminUid'] ?? '—' : adminEmail} · '
                          '${formatarData(lerData(data['criadoEm']))}',
                        ),
                        isThreeLine: true,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    ),
  );

  String _auditTitle(Map<String, dynamic> data) =>
      (data['acao'] as String? ?? 'Ação administrativa')
          .replaceAll('_', ' ')
          .split(' ')
          .map(
            (word) => word.isEmpty
                ? word
                : '${word[0].toUpperCase()}${word.substring(1)}',
          )
          .join(' ');
}

class _OccurrenceCard extends StatelessWidget {
  const _OccurrenceCard({
    required this.occurrence,
    required this.onStatus,
    required this.onEdit,
    required this.onVisibility,
    required this.onSoftDelete,
    required this.onPermanentDelete,
  });

  final Occurrence occurrence;
  final VoidCallback onStatus;
  final VoidCallback onEdit;
  final VoidCallback onVisibility;
  final VoidCallback onSoftDelete;
  final VoidCallback onPermanentDelete;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        title: Text(
          '${occurrence.categoryName} · ${rotuloStatus(occurrence.status)}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${occurrence.descricao}\n'
          '${occurrence.bairro} · ${formatarData(occurrence.criadoEm)}'
          '${occurrence.visivel ? '' : ' · Oculta'}',
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          tooltip: 'Ações da ocorrência',
          onSelected: (action) {
            switch (action) {
              case 'status':
                onStatus();
                break;
              case 'edit':
                onEdit();
                break;
              case 'visibility':
                onVisibility();
                break;
              case 'softDelete':
                onSoftDelete();
                break;
              case 'delete':
                onPermanentDelete();
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'status', child: Text('Mudar status')),
            const PopupMenuItem(value: 'edit', child: Text('Corrigir dados')),
            PopupMenuItem(
              value: 'visibility',
              child: Text(occurrence.visivel ? 'Ocultar' : 'Exibir'),
            ),
            const PopupMenuItem(
              value: 'softDelete',
              child: Text('Excluir (ocultar)'),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Text('Apagar definitivamente'),
            ),
          ],
        ),
      ),
    ),
  );
}

class _AdminWidth extends StatelessWidget {
  const _AdminWidth({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 900),
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  );
}

class _Loading extends StatelessWidget {
  const _Loading({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Center(
    child: Semantics(
      liveRegion: true,
      label: label,
      child: const CircularProgressIndicator(),
    ),
  );
}

class _LoadFailure extends StatelessWidget {
  const _LoadFailure({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          liveRegion: true,
          child: Text('Não foi possível carregar os dados.'),
        ),
        const SizedBox(height: 12),
        FilledButton(onPressed: onRetry, child: const Text('Tentar novamente')),
      ],
    ),
  );
}
