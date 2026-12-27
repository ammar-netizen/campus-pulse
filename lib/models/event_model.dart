enum UserRole { student, organiser }

enum EventLevel {
  faculty('Faculty', 5),
  university('University', 10),
  national('National', 15);

  final String label;
  final int meritPoints;
  const EventLevel(this.label, this.meritPoints);
}

class AppUser {
  String name;
  String email;
  String studentOrOrgId;
  String campus;
  String faculty;
  UserRole role;

  AppUser({
    required this.name,
    required this.email,
    required this.studentOrOrgId,
    required this.campus,
    required this.faculty,
    required this.role,
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'CP';
    if (parts.length == 1) return parts[0].substring(0, 1).toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
}

class CampusEvent {
  final String id;
  final String title;
  final String organiserName;
  final String category; // 'Talk', 'Competition', 'Club Activity', 'Programme'
  final EventLevel level;
  final int meritPoints;
  final DateTime dateTime;
  final String timeRange;
  final String venue;
  final String campusLocation;
  final String description;
  final String themeColor; // 'purple', 'teal', 'amber', 'green'
  final bool isTopEvent;
  int bookmarkCount;

  CampusEvent({
    required this.id,
    required this.title,
    required this.organiserName,
    required this.category,
    required this.level,
    int? meritPoints,
    required this.dateTime,
    required this.timeRange,
    required this.venue,
    this.campusLocation = 'UiTM Shah Alam, Selangor',
    required this.description,
    this.themeColor = 'purple',
    this.isTopEvent = false,
    this.bookmarkCount = 0,
  }) : meritPoints = meritPoints ?? level.meritPoints;

  CampusEvent copyWith({
    String? title,
    String? organiserName,
    String? category,
    EventLevel? level,
    int? meritPoints,
    DateTime? dateTime,
    String? timeRange,
    String? venue,
    String? description,
    String? themeColor,
    bool? isTopEvent,
    int? bookmarkCount,
  }) {
    final nextLevel = level ?? this.level;
    return CampusEvent(
      id: id,
      title: title ?? this.title,
      organiserName: organiserName ?? this.organiserName,
      category: category ?? this.category,
      level: nextLevel,
      meritPoints: meritPoints ?? nextLevel.meritPoints,
      dateTime: dateTime ?? this.dateTime,
      timeRange: timeRange ?? this.timeRange,
      venue: venue ?? this.venue,
      campusLocation: campusLocation,
      description: description ?? this.description,
      themeColor: themeColor ?? this.themeColor,
      isTopEvent: isTopEvent ?? this.isTopEvent,
      bookmarkCount: bookmarkCount ?? this.bookmarkCount,
    );
  }

  String get shortDate {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${dateTime.day} ${months[dateTime.month - 1]}';
  }

  String get fullDate {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${days[dateTime.weekday - 1]}, ${dateTime.day} ${months[dateTime.month - 1]} ${dateTime.year}';
  }

  String get monthYearKey {
    const months = [
      'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
      'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'
    ];
    return '${months[dateTime.month - 1]} ${dateTime.year}';
  }
}

class PlannedEventEntry {
  final String eventId;
  String reminder;
  String note;

  PlannedEventEntry({
    required this.eventId,
    this.reminder = '1 hour before event',
    this.note = '',
  });
}

class AppNotification {
  final String id;
  final String badge;
  final String badgeType; // 'gold', 'purple', 'green'
  final String title;
  final String message;
  final String timeAgo;
  final bool isToday;
  final bool isUnread;
  final String? targetEventId;
  final bool opensMeritPlan;

  AppNotification({
    required this.id,
    required this.badge,
    required this.badgeType,
    required this.title,
    required this.message,
    required this.timeAgo,
    this.isToday = true,
    this.isUnread = false,
    this.targetEventId,
    this.opensMeritPlan = false,
  });
}
