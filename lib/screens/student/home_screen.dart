import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../models/event_model.dart';
import '../../state/app_state.dart';
import 'event_detail_screen.dart';
import 'notifications_screen.dart';

class StudentHomeScreen extends StatelessWidget {
  final VoidCallback onOpenMeritPlan;

  const StudentHomeScreen({super.key, required this.onOpenMeritPlan});

  void _showFilterSortModal(BuildContext context, AppState state) {
    String tempCat = state.selectedCategory;
    String tempSort = state.sortBy;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Filter & Sort',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 14),
              const Text(
                'Category',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ['All', 'Talk', 'Competition', 'Club Activity']
                    .map((cat) {
                  return ChoiceChip(
                    label: Text(cat),
                    selected: tempCat == cat,
                    onSelected: (_) => setModalState(() => tempCat = cat),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              const Text(
                'Sort By',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  ChoiceChip(
                    label: const Text('Highest Merit'),
                    selected: tempSort == 'merit',
                    onSelected: (_) => setModalState(() => tempSort = 'merit'),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Earliest Date'),
                    selected: tempSort == 'date',
                    onSelected: (_) => setModalState(() => tempSort = 'date'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        state.resetFilters();
                        Navigator.pop(ctx);
                      },
                      child: const Text('Reset'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        state.setCategory(tempCat);
                        state.setSortBy(tempSort);
                        Navigator.pop(ctx);
                      },
                      child: const Text('Apply'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final topEvents = state.topEvents;
    final events = state.filteredEvents;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Campus Pulse', style: TextStyle(fontSize: 18)),
            Text(
              '${state.studentUser.campus} · ${state.totalPlannedMerit} pts planned',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => NotificationsScreen(
                    onOpenMeritPlan: onOpenMeritPlan,
                  ),
                ),
              );
            },
            icon: Badge(
              isLabelVisible: state.unreadNotificationCount > 0,
              label: Text('${state.unreadNotificationCount}'),
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
          const SizedBox(width: 6),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.border),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Search Bar
          TextField(
            onChanged: state.setSearchQuery,
            decoration: const InputDecoration(
              hintText: 'Search events, clubs, or venues',
              prefixIcon: Icon(Icons.search_rounded, size: 20),
            ),
          ),
          const SizedBox(height: 14),

          // Filter & Sort Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final cat in ['All', 'Talk', 'Competition', 'Club Activity']) ...[
                  ChoiceChip(
                    label: Text(cat == 'Club Activity' ? 'Clubs' : cat),
                    selected: state.selectedCategory == cat,
                    onSelected: (_) => state.setCategory(cat),
                  ),
                  const SizedBox(width: 8),
                ],
                ActionChip(
                  avatar: const Icon(Icons.tune_rounded, size: 16),
                  label: Text(
                    state.sortBy == 'merit' ? 'Merit: High' : 'Date: Soon',
                  ),
                  onPressed: () => _showFilterSortModal(context, state),
                ),
              ],
            ),
          ),

          if (topEvents.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Top Merit Events',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                Text(
                  'This Week',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 118,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: topEvents.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (ctx, i) {
                  final ev = topEvents[i];
                  return GestureDetector(
                    onTap: () => _openDetail(context, ev),
                    child: Container(
                      width: 230,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.accentColor(ev.themeColor),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              StatusPill(
                                text: '+${ev.meritPoints} Merit',
                                bgColor: AppColors.goldSoft,
                                textColor: AppColors.goldText,
                              ),
                              Text(
                                ev.level.label,
                                style: TextStyle(
                                  color: AppColors.white.withOpacity(0.85),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ev.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${ev.shortDate} · ${ev.venue}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppColors.white.withOpacity(0.82),
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],

          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Upcoming Events',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              Text(
                '${events.length} found',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          if (events.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  const Icon(Icons.event_note_outlined,
                      size: 38, color: AppColors.textMuted),
                  const SizedBox(height: 10),
                  const Text(
                    'No upcoming events yet',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    state.allEvents.isEmpty
                        ? 'Events posted by UiTM organisers will appear here.'
                        : 'Try clearing your search or category filter.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 12.5, color: AppColors.textMuted),
                  ),
                  if (state.allEvents.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: state.resetFilters,
                      child: const Text('Clear Filters'),
                    ),
                  ],
                ],
              ),
            )
          else
            ...events.map((ev) => _EventCard(
                  event: ev,
                  bookmarked: state.isBookmarked(ev.id),
                  onTap: () => _openDetail(context, ev),
                  onBookmarkTap: () => state.toggleBookmark(ev.id),
                )),
        ],
      ),
    );
  }

  void _openDetail(BuildContext context, CampusEvent ev) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EventDetailScreen(
          eventId: ev.id,
          onGoToMeritPlan: onOpenMeritPlan,
        ),
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  final CampusEvent event;
  final bool bookmarked;
  final VoidCallback onTap;
  final VoidCallback onBookmarkTap;

  const _EventCard({
    required this.event,
    required this.bookmarked,
    required this.onTap,
    required this.onBookmarkTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accentColor(event.themeColor);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: IntrinsicHeight(
          child: Row(
            children: [
              // Clean 5px left color accent strip
              Container(
                width: 5,
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(11),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(13),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          StatusPill(
                            text: '+${event.meritPoints} Merit',
                            bgColor: AppColors.goldSoft,
                            textColor: AppColors.goldText,
                          ),
                          const SizedBox(width: 6),
                          StatusPill(
                            text: event.category,
                            bgColor: AppColors.primarySoft,
                            textColor: AppColors.primary,
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: onBookmarkTap,
                            child: Icon(
                              bookmarked
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              size: 21,
                              color: bookmarked
                                  ? AppColors.primary
                                  : AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        event.title,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${event.shortDate} · ${event.venue}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        event.organiserName,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
