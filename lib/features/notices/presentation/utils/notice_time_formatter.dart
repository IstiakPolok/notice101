/// Formats `"HH:mm:ss"` (from the mock payload) into a readable localized
/// clock string for English (`9:45 AM`) and Bangla (`সকাল ৯:৪৫`).
String formatNoticeTime(String raw, String languageCode) {
  final parts = raw.split(':');
  if (parts.length < 2) return raw;

  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  if (hour == null || minute == null || hour < 0 || hour > 23) return raw;

  final displayHour = hour % 12 == 0 ? 12 : hour % 12;
  final paddedMinute = minute.toString().padLeft(2, '0');

  if (languageCode == 'bn') {
    final period = switch (hour) {
      >= 5 && < 12 => 'সকাল',
      >= 12 && < 15 => 'দুপুর',
      >= 15 && < 18 => 'বিকাল',
      >= 18 && < 20 => 'সন্ধ্যা',
      _ => 'রাত',
    };
    return '$period ${_toBanglaDigits('$displayHour:$paddedMinute')}';
  }

  final suffix = hour >= 12 ? 'PM' : 'AM';
  return '$displayHour:$paddedMinute $suffix';
}

String formatCount(int count, String languageCode) {
  final raw = count.toString();
  return languageCode == 'bn' ? _toBanglaDigits(raw) : raw;
}

String _toBanglaDigits(String input) {
  const digits = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
  final buffer = StringBuffer();
  for (final unit in input.codeUnits) {
    if (unit >= 48 && unit <= 57) {
      buffer.write(digits[unit - 48]);
    } else {
      buffer.writeCharCode(unit);
    }
  }
  return buffer.toString();
}
