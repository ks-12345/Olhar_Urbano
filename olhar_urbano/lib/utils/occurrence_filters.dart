import '../models/occurrence_model.dart';

enum PeriodFilter { last7Days, last30Days, all }

class OccurrenceFilters {
  const OccurrenceFilters({
    this.categoryId,
    this.status,
    this.bairro = '',
    this.period = PeriodFilter.all,
  });

  final String? categoryId;
  final String? status;
  final String bairro;
  final PeriodFilter period;

  bool get isActive =>
      categoryId != null ||
      status != null ||
      bairro.trim().isNotEmpty ||
      period != PeriodFilter.all;

  List<Occurrence> apply(
    Iterable<Occurrence> occurrences, {
    DateTime? now,
  }) {
    final reference = now ?? DateTime.now();
    final threshold = switch (period) {
      PeriodFilter.last7Days => reference.subtract(const Duration(days: 7)),
      PeriodFilter.last30Days => reference.subtract(const Duration(days: 30)),
      PeriodFilter.all => null,
    };
    final normalizedNeighborhood = bairro.trim().toLowerCase();

    return occurrences.where((occurrence) {
      final createdAt = occurrence.criadoEm;
      return (categoryId == null || occurrence.categoryId == categoryId) &&
          (status == null || occurrence.status == status) &&
          (normalizedNeighborhood.isEmpty ||
              occurrence.bairro.toLowerCase().contains(normalizedNeighborhood)) &&
          (threshold == null ||
              (createdAt != null && !createdAt.isBefore(threshold)));
    }).toList();
  }
}
