const meses = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];

String fecha(DateTime? d) {
  if (d == null) return '';
  final l = d.toLocal();
  return '${l.day} ${meses[l.month - 1]} ${l.year}';
}

String hora(DateTime d) {
  final l = d.toLocal();
  return '${l.hour.toString().padLeft(2, '0')}:${l.minute.toString().padLeft(2, '0')}';
}

String unir(List<String?> partes) => partes.where((p) => p != null && p.isNotEmpty).join(' · ');
