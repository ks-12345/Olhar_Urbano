import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../screens/auth/auth_screen.dart';
import '../services/auth_service.dart';
import '../services/report_service.dart';

class OccurrenceReportButton extends StatefulWidget {
  const OccurrenceReportButton({
    super.key,
    required this.occurrenceId,
    required this.firebaseAuth,
    required this.firestore,
  });

  final String occurrenceId;
  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;

  @override
  State<OccurrenceReportButton> createState() => _OccurrenceReportButtonState();
}

class _OccurrenceReportButtonState extends State<OccurrenceReportButton> {
  bool _sending = false;

  Future<void> _report() async {
    var user = widget.firebaseAuth.currentUser;
    if (user == null) {
      final authenticated = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => AuthScreen(
            authService: AuthService(
              firebaseAuth: widget.firebaseAuth,
              firestore: widget.firestore,
            ),
          ),
        ),
      );
      if (authenticated != true || !mounted) return;
      user = widget.firebaseAuth.currentUser;
    }
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Entre na sua conta para denunciar.')),
      );
      return;
    }

    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const _ReportReasonDialog(),
    );
    if (reason == null || !mounted) return;

    setState(() => _sending = true);
    try {
      await ReportService(firestore: widget.firestore).createReport(
        occurrenceId: widget.occurrenceId,
        reporterId: user.uid,
        motivo: reason,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Denúncia enviada para análise.')),
      );
    } on StateError catch (error, stackTrace) {
      debugPrint('Denúncia não enviada: ${error.message}\n$stackTrace');
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    } catch (error, stackTrace) {
      debugPrint('Falha ao enviar denúncia: $error\n$stackTrace');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível enviar a denúncia. Tente novamente.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: _sending ? null : _report,
        icon: _sending
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.flag_outlined),
        label: Text(_sending ? 'Enviando denúncia...' : 'Denunciar'),
      ),
    );
  }
}

class _ReportReasonDialog extends StatefulWidget {
  const _ReportReasonDialog();

  @override
  State<_ReportReasonDialog> createState() => _ReportReasonDialogState();
}

class _ReportReasonDialogState extends State<_ReportReasonDialog> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Denunciar ocorrência'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          minLines: 3,
          maxLines: 6,
          maxLength: 1000,
          decoration: const InputDecoration(
            labelText: 'Motivo da denúncia',
            hintText: 'Explique por que este relato deve ser analisado.',
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            final length = value?.trim().length ?? 0;
            if (length < 10) {
              return 'Descreva o motivo com pelo menos 10 caracteres.';
            }
            if (length > 1000) {
              return 'O motivo deve ter no máximo 1000 caracteres.';
            }
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              Navigator.pop(context, _controller.text.trim());
            }
          },
          child: const Text('Enviar denúncia'),
        ),
      ],
    );
  }
}
