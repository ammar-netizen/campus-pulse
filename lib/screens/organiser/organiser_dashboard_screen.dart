import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../models/event_model.dart';
import '../../state/app_state.dart';
import '../student/event_detail_screen.dart';
import 'create_event_screen.dart';

class OrganiserDashboardScreen extends StatelessWidget {
  final VoidCallback onPostEventTap;

  const OrganiserDashboardScreen({super.key, required this.onPostEventTap});

  void _showConfirmDelete(
      BuildContext context, AppState state, CampusEvent event) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete This Event?',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        content: const Text(
          'This event will be removed from the student feed and saved lists. This action cannot be undone.',
          style: TextStyle(fontSize: 13, color: AppColors.textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              state.deleteEvent(event.id);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.rose),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final events = state.organiserEvents;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Organiser Dashboard', style: TextStyle(fontSize: 18)),
            Text(
              '${state.displayName} · ${state.organiserUser.campus}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.border),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Clean Summary Row
          Row(
            children: [
              _statCard('${events.length}', 'Posted Events'),
              const SizedBox(width: 10),
              _statCard('${state.organiserTotalBookmarks}', 'Bookmarks'),
              const SizedBox(width: 10),
              _statCard('${state.notifications.length}', 'Alerts Sent'),
            ],
          ),
          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'My Posted Events',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              Text(
                '${events.length} total',
                style:
                    const TextStyle(fontSize: 12, color: AppColors.textMuted),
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
                  const Icon(Icons.campaign_outlined,
                      size: 38, color: AppColors.textMuted),
                  const SizedBox(height: 10),
                  const Text(
                    'No events posted yet',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Create your first campus event to notify UiTM students.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    onPressed: onPostEventTap,
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Post New Event'),
                  ),
                ],
              ),
            )
          else ...[
            ...events.map((ev) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const StatusPill(
                            text: 'Published',
                            bgColor: AppColors.greenSoft,
                            textColor: AppColors.green,
                          ),
                          StatusPill(
                            text: '${ev.level.label} · +${ev.meritPoints} pts',
                            bgColor: AppColors.goldSoft,
                            textColor: AppColors.goldText,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EventDetailScreen(eventId: ev.id),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ev.title,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${ev.shortDate} ${ev.dateTime.year} · ${ev.venue}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Divider(height: 1, color: AppColors.border),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.bookmark_outline_rounded,
                                  size: 16, color: AppColors.primary),
                              const SizedBox(width: 4),
                              Text(
                                '${ev.bookmarkCount} saved',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              TextButton(
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        CreateEventScreen(editingEvent: ev),
                                  ),
                                ),
                                style: TextButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                ),
                                child: const Text('Edit'),
                              ),
                              TextButton(
                                onPressed: () =>
                                    _showConfirmDelete(context, state, ev),
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.rose,
                                  visualDensity: VisualDensity.compact,
                                ),
                                child: const Text('Delete'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                )),
            const SizedBox(height: 6),
            ElevatedButton.icon(
              onPressed: onPostEventTap,
              icon: const Icon(Icons.add_rounded, size: 19),
              label: const Text('Post New Event'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _statCard(String value, String label) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      );
}
