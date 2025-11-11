import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

/// Utility class untuk format tanggal
class DateFormatter {
  static final languages = {
    '': 'id_ID',
    'id': 'id_ID',
    'ar': 'ar_SA',
    'de': 'de_DE',
    'en': 'en_US',
    'es': 'es_ES',
    'fr': 'fr_FR',
    'he': 'he_IL',
    'it': 'it_IT',
    'nl': 'nl_NL',
    'no': 'no_NO',
    'pt': 'pt_PT',
    'ru': 'ru_RU',
    'sv': 'sv_SE',
    'ud': 'ud_PK',
    'zh': 'zh_CN',
  };

  /// Format tanggal dari ISO 8601 ke format yang lebih readable
  static String formatDate(String isoDate, String? languageCode) {
    try {
      final dateTime = DateTime.parse(isoDate);
      final now = DateTime.now();
      final difference = now.difference(dateTime);

      // Jika kurang dari 1 jam
      if (languages[languageCode] == 'id_ID' && difference.inHours < 1) {
        return '${difference.inMinutes} menit yang lalu';
      }
      // Jika kurang dari 24 jam
      else if (languages[languageCode] == 'id_ID' && difference.inHours < 24) {
        return '${difference.inHours} jam yang lalu';
      }
      // Jika kurang dari 7 hari
      else if (languages[languageCode] == 'id_ID' && difference.inDays < 7) {
        return '${difference.inDays} hari yang lalu';
      }
      // Format tanggal lengkap
      else {
        return DateFormat('dd MMM yyyy, HH:mm', languages[languageCode] ?? 'id_ID').format(dateTime);
      }
    } catch (e) {
      return formatFullDate(isoDate, languages[languageCode]);
    }
  }

  /// Format tanggal lengkap
  static String formatFullDate(String isoDate, String? languageCode) {
    try {
      final dateTime = DateTime.parse(isoDate);
      return DateFormat('EEEE, dd MMMM yyyy', languages[languageCode] ?? 'id_ID').format(dateTime);
    } catch (e) {
      return isoDate;
    }
  }
}
