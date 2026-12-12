const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

/// Contoh: 8 Des 2026.
String formatDate(DateTime date) => '${date.day} ${_months[date.month - 1]} ${date.year}';