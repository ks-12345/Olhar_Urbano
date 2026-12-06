import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

double? lerDouble(dynamic valor) => valor is num ? valor.toDouble() : null;

DateTime? lerData(dynamic valor) {
  if (valor is Timestamp) return valor.toDate();
  if (valor is DateTime) return valor;
  return null;
}

String formatarData(DateTime? data) {
  if (data == null) return '—';
  String dois(int n) => n.toString().padLeft(2, '0');
  return '${dois(data.day)}/${dois(data.month)}/${data.year}';
}

/// Agrupa os valores de status do contrato Firestore para apresentação.
String grupoStatus(String status) {
  switch (status.toLowerCase()) {
    case 'registrada':
    case 'aberta':
    case 'em_analise':
      return 'aberta';
    case 'em_andamento':
      return 'andamento';
    case 'resolvida':
    case 'concluida':
      return 'resolvida';
    case 'rejeitada':
    case 'duplicada':
      return 'outro';
    case 'planejada':
      return 'planejada';
    default:
      return 'outro';
  }
}

String rotuloStatus(String status) {
  switch (status) {
    case 'registrada':
      return 'Aguardando análise';
    case 'aberta':
      return 'Aberta';
    case 'em_analise':
      return 'Em análise';
    case 'em_andamento':
      return 'Em andamento';
    case 'resolvida':
      return 'Resolvida';
    case 'planejada':
      return 'Planejada';
    case 'concluida':
      return 'Concluída';
    case 'rejeitada':
      return 'Rejeitada';
    case 'duplicada':
      return 'Duplicada';
    default:
      if (status.trim().isEmpty) return 'Sem status';
      final limpo = status.replaceAll('_', ' ').trim();
      return limpo[0].toUpperCase() + limpo.substring(1);
  }
}

Color corStatus(String status) {
  switch (grupoStatus(status)) {
    case 'aberta':
      return AppColors.yellow;
    case 'andamento':
      return AppColors.orangeDark;
    case 'resolvida':
      return AppColors.secondary;
    case 'planejada':
      return const Color(0xFF5A3B7A);
    default:
      return const Color(0xFF4B5563);
  }
}

IconData iconeCategoria(String categoryId) {
  switch (categoryId) {
    case 'acessibilidade':
      return Icons.accessible;
    case 'infraestrutura':
      return Icons.route;
    case 'seguranca_risco':
      return Icons.warning_amber;
    case 'pontos_positivos':
      return Icons.check_circle_outline;
    case 'obras_interdicoes':
      return Icons.engineering_outlined;
    default:
      return Icons.more_horiz;
  }
}

String rotuloCategoria(String categoryId) {
  switch (categoryId) {
    case 'acessibilidade':
      return 'Acessibilidade';
    case 'infraestrutura':
      return 'Infraestrutura';
    case 'seguranca_risco':
      return 'Segurança e risco';
    case 'pontos_positivos':
      return 'Pontos positivos';
    case 'obras_interdicoes':
      return 'Obras e interdições';
    default:
      return 'Outra categoria';
  }
}

String rotuloImpacto(String impacto) {
  switch (impacto) {
    case 'baixo':
      return 'Baixo';
    case 'medio':
      return 'Médio';
    case 'alto':
      return 'Alto';
    default:
      return impacto;
  }
}

class StatusChip extends StatelessWidget {
  final String status;

  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final cor = corStatus(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: cor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        rotuloStatus(status),
        style: TextStyle(
          color: AppColors.dark,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class MensagemCentral extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String? detalhe;

  const MensagemCentral({
    super.key,
    required this.icone,
    required this.titulo,
    this.detalhe,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Semantics(
          liveRegion: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icone, size: 42, color: AppColors.primary),
              const SizedBox(height: 12),
              Text(
                titulo,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.dark,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (detalhe != null) ...[
                const SizedBox(height: 6),
                Text(
                  detalhe!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.text, height: 1.4),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
