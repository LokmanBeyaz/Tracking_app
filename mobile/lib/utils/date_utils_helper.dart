import 'package:intl/intl.dart';
import 'package:easy_localization/easy_localization.dart';

class DateUtilsHelper {
  static String formatRelativeTime(DateTime? date) {
    if (date == null) return 'common.never_scanned'.tr();

    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inSeconds < 60) {
      return 'common.just_now'.tr();
    } else if (difference.inMinutes < 60) {
      return 'common.minutes_ago'.tr(namedArgs: {
        'count': difference.inMinutes.toString(),
      });
    } else if (difference.inHours < 24) {
      return 'common.hours_ago'.tr(namedArgs: {
        'count': difference.inHours.toString(),
      });
    } else if (difference.inDays < 7) {
      return 'common.days_ago'.tr(namedArgs: {
        'count': difference.inDays.toString(),
      });
    } else {
      return DateFormat('dd.MM.yyyy HH:mm').format(date);
    }
  }

  static bool isStale(DateTime? date) {
    if (date == null) return true;
    final now = DateTime.now();
    return now.difference(date).inHours >= 24;
  }
}
