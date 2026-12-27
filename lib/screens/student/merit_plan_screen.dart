import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../models/event_model.dart';
import '../../state/app_state.dart';
import 'event_detail_screen.dart';

class MeritPlanScreen extends StatelessWidget {
  final VoidCallback onAddEventTap;

  const MeritPlanScreen({super.key, required this.onAddEventTap});

  void _showSetGoalDialog(BuildContext context, AppState state) {
    final ctrl = TextEditingController(text: '${state.meritGoal}');
    int selectedPreset = state.meritGoal;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'Set Merit Goal',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Choose your target merit points for this semester.',
                style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [40, 60, 80, 100].map((val) {
                  return ChoiceChip(
                    label: Text('$val pts'),
                    selected: selectedPreset == val,
                    onSelected: (_) => setModalState(() {
                      selectedPreset = val;
                      ctrl.text = '$val';
                    }),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Custom Target (Points)',
                ),
                onChanged: (v) {
                  final parsed = int.tryParse(v);
                  if (parsed != null) {
                    setModalState(() => selectedPreset = parsed);
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final val = int.tryParse(ctrl.text.trim());
                if (val != null && val > 0) {
                  state.setMeritGoal(val);
                }
                Navigator.pop(ctx);
              },
              child: const Text('Save Goal'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditPlanDialog(
      BuildContext context, AppState state, CampusEvent event) {
    final entry = state.getPlanEntry(event.id);
    String reminder = entry?.reminder ?? '1 hour before event';
    final noteCtrl = TextEditingController(text: entry?.note ?? '');

    final reminderOptions = [
      '30 minutes before event',
      '1 hour before event',
      '1 day before event',
      'No reminder',
    ];
    if (!reminderOptions.contains(reminder)) {
      reminderOptions.add(reminder);
    }

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'Edit Planned Event',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${event.title} (+${event.meritPoints} pts)',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: reminder,
                decoration: const InputDecoration(labelText: 'Event Reminder'),
                items: reminderOptions
                    .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setModalState(() => reminder = v);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: noteCtrl,
                decoration: const InputDecoration(
                  labelText: 'Personal Note',
                  hintText: 'Optional note for this event',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                state.updatePlanEntry(
                  event.id,
                  reminder: reminder,
                  note: noteCtrl.text.trim(),
                );
                Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showRemovePlanDialog(
      BuildContext context, AppState state, CampusEvent event) {
    final newTotal =
        (state.totalPlannedMerit - event.meritPoints).clamp(0, 9999);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Remove From Merit Plan?',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Remove ${event.title} (+${event.meritPoints} pts)? Your total planned merit will update to $newTotal pts.',
          style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              state.removeFromPlan(event.id);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.rose),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final total = state.totalPlannedMerit;
    final goal = state.meritGoal;
    final remaining = (goal - total).clamp(0, 9999);
    final pct = (state.meritProgress * 100).round();
    final byCat = state.meritByCategory;
    final byMonth = state.eventsByMonth;
    final saved = state.savedEvents;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Merit Plan'),
        actions: [
          TextButton.icon(
            onPressed: () => _showSetGoalDialog(context, state),
            icon: const Icon(Icons.edit_outlined, size: 16),
            label: const Text('Set Goal'),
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
          // Total Planned Merit Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'TOTAL PLANNED MERIT',
                      style: TextStyle(
                        color: AppColors.goldSoft,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                    Text(
                      '${saved.length} event${saved.length == 1 ? '' : 's'}',
                      style: TextStyle(
                        color: AppColors.white.withOpacity(0.85),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '$total',
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '/ $goal pts target',
                      style: const TextStyle(
                        color: AppColors.goldSoft,
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: state.meritProgress,
                    minHeight: 7,
                    backgroundColor: AppColors.white.withOpacity(0.22),
                    valueColor: const AlwaysStoppedAnimation(AppColors.gold),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  remaining == 0
                      ? 'Goal reached ($pct% of semester target)'
                      : '$pct% of target · $remaining pts remaining',
                  style: TextStyle(
                    color: AppColors.white.withOpacity(0.88),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Breakdown by Category
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'By Category',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                if (byCat.isEmpty)
                  const Text(
                    'Bookmark events to see your breakdown by category.',
                    style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                  )
                else
                  ...byCat.entries.map((entry) {
                    final ratio = total == 0 ? 0.0 : entry.value / total;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(entry.key,
                                  style: const TextStyle(fontSize: 13)),
                              Text(
                                '${entry.value} pts (${(ratio * 100).round()}%)',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: LinearProgressIndicator(
                              value: ratio,
                              minHeight: 6,
                              backgroundColor: AppColors.background,
                              valueColor: const AlwaysStoppedAnimation(
                                  AppColors.primary),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Breakdown by Month
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'By Month',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                if (byMonth.isEmpty)
                  const Text(
                    'No planned events yet.',
                    style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                  )
                else
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: byMonth.entries.map((e) {
                      final pts =
                          e.value.fold(0, (s, ev) => s + ev.meritPoints);
                      return Container(
                        width: 112,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              e.key,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$pts pts',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${e.value.length} event${e.value.length == 1 ? '' : 's'}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Planned Events Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'My Planned Events',
                style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
              ),
              TextButton.icon(
                onPressed: onAddEventTap,
                icon: const Icon(Icons.add_rounded, size: 17),
                label: const Text('Add Event'),
              ),
            ],
          ),

          if (saved.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: const Center(
                child: Text(
                  'No events in your merit plan yet. Browse Explore to bookmark events.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                ),
              ),
            )
          else
            ...saved.map((ev) {
              final entry = state.getPlanEntry(ev.id);
              return Container(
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
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EventDetailScreen(eventId: ev.id),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ev.title,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${ev.shortDate} · ${ev.venue}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          StatusPill(
                            text: '+${ev.meritPoints} pts',
                            bgColor: AppColors.goldSoft,
                            textColor: AppColors.goldText,
                          ),
                        ],
                      ),
                    ),
                    if (entry != null && entry.note.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Note: ${entry.note}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    const Divider(height: 1, color: AppColors.border),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Reminder: ${entry?.reminder ?? '1 hour before'}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textMuted,
                          ),
                        ),
                        Row(
                          children: [
                            TextButton(
                              onPressed: () =>
                                  _showEditPlanDialog(context, state, ev),
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                              ),
                              child: const Text('Edit'),
                            ),
                            TextButton(
                              onPressed: () =>
                                  _showRemovePlanDialog(context, state, ev),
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
              );
            }),
        ],
      ),
    );
  }
}
