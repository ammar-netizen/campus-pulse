import 'package:flutter/material.dart';
import '../models/event_model.dart';

class AppState extends ChangeNotifier {
  bool isLoggedIn = false;
  UserRole activeRole = UserRole.student;

  AppUser studentUser = AppUser(
    name: '',
    email: '',
    studentOrOrgId: '',
    campus: 'UiTM Shah Alam',
    faculty: '',
    role: UserRole.student,
  );

  AppUser organiserUser = AppUser(
    name: '',
    email: '',
    studentOrOrgId: '',
    campus: 'UiTM Shah Alam',
    faculty: '',
    role: UserRole.organiser,
  );

  AppUser get currentUser =>
      activeRole == UserRole.student ? studentUser : organiserUser;

  String get displayName {
    final n = currentUser.name.trim();
    if (n.isNotEmpty) return n;
    final email = currentUser.email.trim();
    if (email.contains('@')) return email.split('@').first;
    return activeRole == UserRole.student ? 'Student' : 'Organiser';
  }

  // Settings preferences
  bool newEventAlerts = true;
  String savedEventReminder = '1 hour before';
  bool weeklyMeritReminders = true;
  String appLanguage = 'English';

  // Merit Plan Goal (student can customize)
  int meritGoal = 60;

  // Search, filter & sort
  String searchQuery = '';
  String selectedCategory = 'All';
  String sortBy = 'merit'; // 'merit' | 'date'

  // Real runtime lists (start empty — populated by organisers / backend API)
  final List<CampusEvent> _events = [];
  final Map<String, PlannedEventEntry> _plannedEntries = {};
  final List<AppNotification> _notifications = [];

  List<CampusEvent> get allEvents => List.unmodifiable(_events);
  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  int get unreadNotificationCount =>
      _notifications.where((n) => n.isUnread).length;

  List<CampusEvent> get topEvents {
    final sorted = List<CampusEvent>.from(_events)
      ..sort((a, b) => b.meritPoints.compareTo(a.meritPoints));
    return sorted.take(3).toList();
  }

  List<CampusEvent> get filteredEvents {
    Iterable<CampusEvent> list = _events;
    if (selectedCategory != 'All') {
      list = list.where((e) => e.category == selectedCategory);
    }
    if (searchQuery.trim().isNotEmpty) {
      final q = searchQuery.trim().toLowerCase();
      list = list.where((e) =>
          e.title.toLowerCase().contains(q) ||
          e.organiserName.toLowerCase().contains(q) ||
          e.venue.toLowerCase().contains(q) ||
          e.category.toLowerCase().contains(q));
    }
    final result = list.toList();
    if (sortBy == 'merit') {
      result.sort((a, b) => b.meritPoints.compareTo(a.meritPoints));
    } else {
      result.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    }
    return result;
  }

  List<CampusEvent> get organiserEvents {
    final orgName = organiserUser.name.trim().isEmpty
        ? displayName
        : organiserUser.name.trim();
    return _events.where((e) => e.organiserName == orgName).toList();
  }

  int get organiserTotalBookmarks =>
      organiserEvents.fold(0, (sum, e) => sum + e.bookmarkCount);

  List<CampusEvent> get savedEvents =>
      _events.where((e) => _plannedEntries.containsKey(e.id)).toList();

  bool isBookmarked(String eventId) => _plannedEntries.containsKey(eventId);

  PlannedEventEntry? getPlanEntry(String eventId) => _plannedEntries[eventId];

  CampusEvent? getEventById(String id) {
    try {
      return _events.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  // Merit Plan Calculations
  int get totalPlannedMerit =>
      savedEvents.fold(0, (sum, e) => sum + e.meritPoints);

  double get meritProgress =>
      meritGoal <= 0 ? 0 : (totalPlannedMerit / meritGoal).clamp(0.0, 1.0);

  Map<String, int> get meritByCategory {
    final map = <String, int>{};
    for (final e in savedEvents) {
      map[e.category] = (map[e.category] ?? 0) + e.meritPoints;
    }
    return map;
  }

  Map<String, List<CampusEvent>> get eventsByMonth {
    final map = <String, List<CampusEvent>>{};
    for (final e in savedEvents) {
      final key = e.monthYearKey;
      map.putIfAbsent(key, () => []).add(e);
    }
    return map;
  }

  // Auth Actions
  void signIn(UserRole role, {required String email}) {
    activeRole = role;
    isLoggedIn = true;
    final cleanEmail = email.trim();
    if (role == UserRole.student) {
      studentUser.email = cleanEmail;
      if (studentUser.name.trim().isEmpty && cleanEmail.contains('@')) {
        studentUser.name = cleanEmail.split('@').first;
      }
    } else {
      organiserUser.email = cleanEmail;
      if (organiserUser.name.trim().isEmpty && cleanEmail.contains('@')) {
        organiserUser.name = cleanEmail.split('@').first;
      }
    }
    notifyListeners();
  }

  void register({
    required UserRole role,
    required String name,
    required String id,
    required String email,
    required String campus,
  }) {
    activeRole = role;
    isLoggedIn = true;
    if (role == UserRole.student) {
      studentUser = AppUser(
        name: name.trim(),
        email: email.trim(),
        studentOrOrgId: id.trim(),
        campus: campus,
        faculty: '',
        role: UserRole.student,
      );
    } else {
      organiserUser = AppUser(
        name: name.trim(),
        email: email.trim(),
        studentOrOrgId: id.trim(),
        campus: campus,
        faculty: '',
        role: UserRole.organiser,
      );
    }
    notifyListeners();
  }

  void signOut() {
    isLoggedIn = false;
    notifyListeners();
  }

  // Profile & Settings Actions
  void updateProfile({
    required String name,
    required String campus,
    required String faculty,
  }) {
    currentUser.name = name;
    currentUser.campus = campus;
    currentUser.faculty = faculty;
    notifyListeners();
  }

  void toggleNewEventAlerts(bool val) {
    newEventAlerts = val;
    notifyListeners();
  }

  void toggleWeeklyMeritReminders(bool val) {
    weeklyMeritReminders = val;
    notifyListeners();
  }

  // Search / Filter / Sort Actions
  void setSearchQuery(String q) {
    searchQuery = q;
    notifyListeners();
  }

  void setCategory(String category) {
    selectedCategory = category;
    notifyListeners();
  }

  void setSortBy(String sort) {
    sortBy = sort;
    notifyListeners();
  }

  void resetFilters() {
    selectedCategory = 'All';
    sortBy = 'merit';
    searchQuery = '';
    notifyListeners();
  }

  // Merit Plan & Bookmark Actions
  void setMeritGoal(int newGoal) {
    if (newGoal > 0) {
      meritGoal = newGoal;
      notifyListeners();
    }
  }

  void toggleBookmark(String eventId) {
    final ev = getEventById(eventId);
    if (ev == null) return;
    if (_plannedEntries.containsKey(eventId)) {
      _plannedEntries.remove(eventId);
      ev.bookmarkCount = (ev.bookmarkCount - 1).clamp(0, 9999);
    } else {
      _plannedEntries[eventId] = PlannedEventEntry(eventId: eventId);
      ev.bookmarkCount += 1;
    }
    notifyListeners();
  }

  void updatePlanEntry(String eventId,
      {required String reminder, required String note}) {
    final entry = _plannedEntries[eventId];
    if (entry != null) {
      entry.reminder = reminder;
      entry.note = note;
      notifyListeners();
    }
  }

  void removeFromPlan(String eventId) {
    if (_plannedEntries.containsKey(eventId)) {
      _plannedEntries.remove(eventId);
      final ev = getEventById(eventId);
      if (ev != null) {
        ev.bookmarkCount = (ev.bookmarkCount - 1).clamp(0, 9999);
      }
      notifyListeners();
    }
  }

  // Organiser Event CRUD Actions
  void createEvent({
    required String title,
    required String category,
    required EventLevel level,
    required DateTime dateTime,
    required String timeRange,
    required String venue,
    required String description,
    required String themeColor,
  }) {
    final orgName = organiserUser.name.trim().isEmpty
        ? displayName
        : organiserUser.name.trim();
    final newId = 'ev-${DateTime.now().millisecondsSinceEpoch}';
    final ev = CampusEvent(
      id: newId,
      title: title,
      organiserName: orgName,
      category: category,
      level: level,
      meritPoints: level.meritPoints,
      dateTime: dateTime,
      timeRange: timeRange,
      venue: venue,
      description: description,
      themeColor: themeColor,
      bookmarkCount: 0,
    );
    _events.insert(0, ev);
    _notifications.insert(
      0,
      AppNotification(
        id: 'n-${DateTime.now().millisecondsSinceEpoch}',
        badge: 'New Event · +${ev.meritPoints} Merit',
        badgeType: 'gold',
        title: ev.title,
        message:
            '${ev.organiserName} posted a ${ev.level.label}-level event at ${ev.venue}.',
        timeAgo: 'Just now',
        isToday: true,
        isUnread: true,
        targetEventId: ev.id,
      ),
    );
    notifyListeners();
  }

  void updateEvent(CampusEvent updated) {
    final idx = _events.indexWhere((e) => e.id == updated.id);
    if (idx != -1) {
      _events[idx] = updated;
      notifyListeners();
    }
  }

  void deleteEvent(String eventId) {
    _events.removeWhere((e) => e.id == eventId);
    _plannedEntries.remove(eventId);
    notifyListeners();
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState notifier,
    required super.child,
  }) : super(notifier: notifier);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'No AppStateScope found in widget tree');
    return scope!.notifier!;
  }
}
