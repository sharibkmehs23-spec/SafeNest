String formatMoney(double amount) {
  final hasDecimals = amount % 1 != 0;
  final text = amount.abs().toStringAsFixed(hasDecimals ? 2 : 0);
  return '${amount < 0 ? '-' : ''}₹$text';
}

String formatPrivateMoney(double amount, bool hideBalances) {
  return hideBalances ? '₹••••' : formatMoney(amount);
}

String formatDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';
}

String formatReminderTime(int hour, int minute) {
  final displayHour = hour % 12 == 0 ? 12 : hour % 12;
  final suffix = hour >= 12 ? 'PM' : 'AM';
  return '${displayHour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $suffix';
}

bool isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}
