import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme.dart';
import '../../models/event_model.dart';
import '../../state/app_state.dart';

class EventDetailScreen extends StatelessWidget {
  final String eventId;
  final VoidCallback? onGoToMeritPlan;

  const EventDetailScreen({
    super.key,
    required this.eventId,
    this.onGoToMeritPlan,
  });

  void _showShareSheet(BuildContext context, CampusEvent event) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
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
              'Share Event',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              '${event.title} (+${event.meritPoints} Merit)',
              style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted),
            ),
            const SizedBox(height: 14),
            ListTile(
              leading: const Icon(Icons.copy_rounded, color: AppColors.primary),
              title: const Text('Copy Event Details'),
              onTap: () {
                Clipboard.setData(ClipboardData(
                  text:
                      '${event.title} (+${event.meritPoints} Merit)\n${event.fullDate}, ${event.timeRange}\nVenue: ${event.venue}',
                ));
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Event details copied to clipboard.'),
                    backgroundColor: AppColors.primary,
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.chat_bubble_outline_rounded,
                  color: AppColors.green),
              title: const Text('Share via WhatsApp'),
              onTap: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Ready to share to WhatsApp.'),
                    backgroundColor: AppColors.primary,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final event = state.getEventById(eventId);
    if (event == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Event Details')),
        body: const Center(child: Text('Event not found.')),
      );
    }

    final bookmarked = state.isBookmarked(event.id);
    final accent = AppColors.accentColor(event.themeColor);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Details'),
        actions: [
          IconButton(
            onPressed: () => _showShareSheet(context, event),
            icon: const Icon(Icons.share_outlined),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.border),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Solid Accent Banner Header
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          StatusPill(
                            text: '+${event.meritPoints} Merit Points',
                            bgColor: AppColors.goldSoft,
                            textColor: AppColors.goldText,
                          ),
                          const SizedBox(width: 8),
                          StatusPill(
                            text: '${event.level.label} Level',
                            bgColor: AppColors.white,
                            textColor: accent,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        event.title,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${event.category} · Organised by ${event.organiserName}',
                        style: TextStyle(
                          color: AppColors.white.withOpacity(0.88),
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Date & Venue Card
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.calendar_today_outlined,
                            color: AppColors.primary),
                        title: Text(
                          event.fullDate,
                          style: const TextStyle(
                              fontSize: 13.5, fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          event.timeRange,
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textMuted),
                        ),
                      ),
                      const Divider(
                          height: 1,
                          indent: 16,
                          endIndent: 16,
                          color: AppColors.border),
                      ListTile(
                        leading: const Icon(Icons.location_on_outlined,
                            color: AppColors.primary),
                        title: Text(
                          event.venue,
                          style: const TextStyle(
                              fontSize: 13.5, fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          event.campusLocation,
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textMuted),
                        ),
                        trailing: TextButton(
                          onPressed: () {
                            Clipboard.setData(ClipboardData(
                                text:
                                    '${event.venue}, ${event.campusLocation}'));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Venue address copied.'),
                                backgroundColor: AppColors.primary,
                              ),
                            );
                          },
                          child: const Text('Copy'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                const Text(
                  'About This Event',
                  style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  event.description,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.5,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),

          // Sticky Bottom Action Bar
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            decoration: const BoxDecoration(
              color: AppColors.white,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Merit Points',
                      style:
                          TextStyle(fontSize: 11, color: AppColors.textMuted),
                    ),
                    Text(
                      '+${event.meritPoints} pts',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      state.toggleBookmark(event.id);
                      final nowSaved = state.isBookmarked(event.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            nowSaved
                                ? 'Saved to My Merit Plan (+${event.meritPoints} pts)'
                                : 'Removed from My Merit Plan',
                          ),
                          backgroundColor: AppColors.primary,
                          action: nowSaved && onGoToMeritPlan != null
                              ? SnackBarAction(
                                  label: 'View Plan',
                                  textColor: AppColors.gold,
                                  onPressed: () {
                                    Navigator.pop(context);
                                    onGoToMeritPlan!();
                                  },
                                )
                              : null,
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          bookmarked ? AppColors.green : AppColors.primary,
                    ),
                    icon: Icon(
                      bookmarked
                          ? Icons.bookmark_added_rounded
                          : Icons.bookmark_add_outlined,
                      size: 19,
                    ),
                    label: Text(
                      bookmarked ? 'Saved in Merit Plan' : 'Bookmark Event',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
