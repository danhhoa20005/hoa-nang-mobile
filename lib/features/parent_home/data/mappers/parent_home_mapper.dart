import '../../../../core/formatting/formatters.dart';
import '../../../../core/network/api_response.dart';
import '../../domain/entities/parent_home_entities.dart';

/// Mapper read-model cho các section trang chủ phụ huynh.
///
/// NOTE: Tách biệt hoàn toàn khỏi mapper của các feature khác để đảm bảo độc lập
/// module và tránh xung đột khi phát triển song song.
abstract final class ParentHomeMapper {
  static int unreadCount(Object? body) {
    final map = requireMap(body);
    return map.intOr('unread').clamp(0, 9999);
  }

  static TodayAttendance? todayAttendance(List<JsonMap> items, String todayKey) {
    if (items.isEmpty || todayKey.trim().isEmpty) return null;
    JsonMap? match;
    for (final item in items) {
      if (_attendanceDateKeyOf(item) == todayKey) {
        match = item;
        break;
      }
    }
    if (match == null) return null;
    return TodayAttendance(
      status: match.str('status'),
      checkInTime: match.dateTime('checkInTime'),
      checkOutTime: match.dateTime('checkOutTime'),
      note: match.strOr('note').trim(),
      recordedByName: match.strOr('recordedByName').trim(),
    );
  }

  static String? _attendanceDateKeyOf(JsonMap item) {
    final explicitKey = item.str('attendanceDateKey')?.trim();
    if (explicitKey != null && explicitKey.isNotEmpty) {
      return explicitKey.length >= 10 ? explicitKey.substring(0, 10) : explicitKey;
    }
    final parsedDate = item.dateTime('date') ?? item.dateTime('attendanceDate');
    return parsedDate == null ? null : SchoolTime.dateKey(parsedDate);
  }

  static TodayCareSummary? todayCareReport(List<JsonMap> items, {required String studentId, required String todayKey}) {
    JsonMap? report;
    for (final item in items) {
      final key = item.str('dateKey');
      final reportDate = item.dateTime('reportDate');
      final resolvedKey = (key != null && key.isNotEmpty)
          ? key.substring(0, key.length >= 10 ? 10 : key.length)
          : (reportDate != null ? SchoolTime.dateKey(reportDate) : null);
      if (resolvedKey == todayKey) {
        report = item;
        break;
      }
    }
    if (report == null) return null;

    var privateNote = '';
    for (final note in report.objList('studentNotes')) {
      if (note.id('studentId') == studentId) {
        privateNote = note.strOr('note').trim();
        break;
      }
    }

    final summary = TodayCareSummary(
      dateKey: todayKey,
      activities: report.strOr('activities').trim(),
      meals: report.strOr('meals').trim(),
      sleep: report.strOr('sleep').trim(),
      health: report.strOr('health').trim(),
      privateNote: privateNote,
      recordedByName: report.strOr('recordedByName').trim(),
      sentAt: report.dateTime('sentAt'),
    );
    return summary.hasContent ? summary : null;
  }

  static TodayMenuSummary? todayMenu(List<JsonMap> menus, {String? classroomId, required DateTime today}) {
    final todayKey = SchoolTime.dateKey(today);
    final targetClassId = classroomId?.trim();
    final hasClassFilter = targetClassId != null && targetClassId.isNotEmpty;

    final matching = menus.where((menu) {
      final rawStatus = menu.str('status')?.trim().toLowerCase() ?? '';
      if (rawStatus != 'published') return false;
      if (hasClassFilter && menu.id('classroomId') != targetClassId) return false;
      final start = menu.dateTime('startDate');
      final end = menu.dateTime('endDate');
      if (start == null || end == null) return false;
      final startKey = SchoolTime.dateKey(start);
      final endKey = SchoolTime.dateKey(end);
      return startKey.compareTo(todayKey) <= 0 && endKey.compareTo(todayKey) >= 0;
    }).toList();
    if (matching.isEmpty) return null;

    // NOTE: Ưu tiên thực đơn của đúng lớp bé đang chọn và ở trạng thái `published`.
    matching.sort((a, b) => _menuPriority(b, targetClassId).compareTo(_menuPriority(a, targetClassId)));

    final dayOfWeek = _weekdayName(today.weekday);
    if (dayOfWeek != null) {
      for (final menu in matching) {
        final summary = _extractDaySummary(menu, dayOfWeek: dayOfWeek, todayKey: todayKey);
        if (summary != null && summary.hasDishes) return summary;
      }
    }
    return TodayMenuSummary(className: matching.first.strOr('className'), isWeekPublished: true);
  }

  static TodayMenuSummary? _extractDaySummary(JsonMap menu, {required String dayOfWeek, required String todayKey}) {
    JsonMap? day;
    for (final d in menu.objList('days')) {
      if (d.str('dayOfWeek')?.toLowerCase() == dayOfWeek) {
        day = d;
        break;
      }
      final date = d.dateTime('date');
      if (date != null && SchoolTime.dateKey(date) == todayKey) {
        day = d;
        break;
      }
    }
    if (day == null) return null;
    final breakfast = _simpleMealDishes(day.obj('breakfast'));
    final lunch = _lunchDishes(day.obj('lunch'));
    final afternoon = _simpleMealDishes(day.obj('afternoonSnack'));
    final snack = afternoon.isNotEmpty ? afternoon : _simpleMealDishes(day.obj('morningSnack'));
    return TodayMenuSummary(
      breakfast: breakfast,
      lunch: lunch,
      afternoonSnack: snack,
      totalCalories: day.intOr('totalCalories'),
      className: menu.strOr('className'),
      isWeekPublished: true,
    );
  }

  static TuitionDueSummary tuitionDue(List<JsonMap> items) {
    var totalRemaining = 0;
    var unpaidCount = 0;
    DateTime? nearestDue;
    for (final item in items) {
      final status = item.strOr('status', 'unpaid');
      if (status == 'paid' || status == 'cancelled') continue;
      final total = item.requireMoney('totalAmount');
      final paid = item.optionalMoney('paidAmount');
      final remaining = (total - paid).clamp(0, total > 0 ? total : 0);
      totalRemaining += remaining;
      unpaidCount += 1;
      final due = item.dateTime('dueDate');
      if (due != null && (nearestDue == null || due.isBefore(nearestDue))) {
        nearestDue = due;
      }
    }
    return TuitionDueSummary(
      totalRemaining: totalRemaining,
      unpaidCount: unpaidCount,
      totalInvoices: items.length,
      nearestDueDate: nearestDue,
    );
  }

  static List<HomeAnnouncementItem> announcements(List<JsonMap> items, {int limit = 2}) {
    return items
        .take(limit)
        .map(
          (json) => HomeAnnouncementItem(
            id: json.id('_id') ?? '',
            title: json.strOr('title').trim(),
            content: json.strOr('content').trim(),
            className: json.strOr('className').trim(),
            createdByName: json.strOr('createdByName').trim(),
            publishedAt: json.dateTime('publishedAt') ?? json.dateTime('createdAt'),
          ),
        )
        .toList(growable: false);
  }

  static int _menuPriority(JsonMap menu, String? classroomId) {
    var score = 0;
    if (classroomId != null && classroomId.isNotEmpty && menu.id('classroomId') == classroomId) score += 2;
    if (menu.str('status')?.toLowerCase() == 'published') score += 1;
    return score;
  }

  static String? _weekdayName(int weekday) => switch (weekday) {
    DateTime.monday => 'monday',
    DateTime.tuesday => 'tuesday',
    DateTime.wednesday => 'wednesday',
    DateTime.thursday => 'thursday',
    DateTime.friday => 'friday',
    DateTime.saturday => 'saturday',
    _ => null,
  };

  static String _simpleMealDishes(JsonMap? meal) {
    if (meal == null) return '';
    final dishes = <String>[];
    final primary = meal.strOr('dishName').trim();
    if (primary.isNotEmpty) dishes.add(primary);
    for (final item in meal.objList('items')) {
      final name = item.strOr('dishName').trim();
      if (name.isNotEmpty && !dishes.contains(name)) dishes.add(name);
    }
    return dishes.join(', ');
  }

  static String _lunchDishes(JsonMap? lunch) {
    if (lunch == null) return '';
    final dishes = <String>[];
    void addDish(String? name) {
      final cleaned = name?.trim() ?? '';
      if (cleaned.isNotEmpty && !dishes.contains(cleaned)) dishes.add(cleaned);
    }

    addDish(lunch.obj('mainDish')?.str('dishName'));
    addDish(lunch.obj('stirFryDish')?.str('dishName'));
    addDish(lunch.obj('soupDish')?.str('dishName'));
    addDish(lunch.obj('dessert')?.str('dishName'));
    for (final key in const ['mainDishes', 'stirFryDishes', 'soupDishes', 'desserts', 'items']) {
      for (final item in lunch.objList(key)) {
        addDish(item.str('dishName'));
      }
    }
    return dishes.join(', ');
  }
}
