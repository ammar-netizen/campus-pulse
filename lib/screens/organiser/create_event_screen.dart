import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../models/event_model.dart';
import '../../state/app_state.dart';

class CreateEventScreen extends StatefulWidget {
  final CampusEvent? editingEvent;
  final VoidCallback? onPublished;

  const CreateEventScreen({
    super.key,
    this.editingEvent,
    this.onPublished,
  });

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _titleCtrl = TextEditingController();
  final _venueCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  String _themeColor = 'purple';
  EventLevel _level = EventLevel.university;
  String _category = 'Talk';
  late DateTime _selectedDate;
  TimeOfDay _selectedTime = const TimeOfDay(hour: 10, minute: 0);

  bool get _isEditing => widget.editingEvent != null;

  @override
  void initState() {
    super.initState();
    final ev = widget.editingEvent;
    if (ev != null) {
      _titleCtrl.text = ev.title;
      _venueCtrl.text = ev.venue;
      _descCtrl.text = ev.description;
      _themeColor = ev.themeColor;
      _level = ev.level;
      _category = ev.category;
      _selectedDate = ev.dateTime;
      _selectedTime =
          TimeOfDay(hour: ev.dateTime.hour, minute: ev.dateTime.minute);
    } else {
      _selectedDate = DateTime.now().add(const Duration(days: 7));
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _venueCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  String _formatDate(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  String _formatTime(TimeOfDay t) {
    final hour = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final min = t.minute.toString().padLeft(2, '0');
    final period = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$min $period';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  void _submit() {
    final title = _titleCtrl.text.trim();
    final venue = _venueCtrl.text.trim();
    if (title.isEmpty || venue.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter both Event Title and Venue.'),
          backgroundColor: AppColors.rose,
        ),
      );
      return;
    }

    final state = AppStateScope.of(context);
    final dt = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );
    final timeRange = _formatTime(_selectedTime);
    final desc = _descCtrl.text.trim().isEmpty
        ? 'No additional description provided.'
        : _descCtrl.text.trim();

    if (_isEditing) {
      state.updateEvent(
        widget.editingEvent!.copyWith(
          title: title,
          category: _category,
          level: _level,
          dateTime: dt,
          timeRange: timeRange,
          venue: venue,
          description: desc,
          themeColor: _themeColor,
        ),
      );
    } else {
      state.createEvent(
        title: title,
        category: _category,
        level: _level,
        dateTime: dt,
        timeRange: timeRange,
        venue: venue,
        description: desc,
        themeColor: _themeColor,
      );
      _titleCtrl.clear();
      _venueCtrl.clear();
      _descCtrl.clear();
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          _isEditing ? 'Event Updated' : 'Event Published',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        content: Text(
          _isEditing
              ? 'Your event has been updated with +${_level.meritPoints} merit points.'
              : 'Your event is now live on the student feed with +${_level.meritPoints} merit points.',
          style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              if (_isEditing) {
                Navigator.pop(context);
              } else if (widget.onPublished != null) {
                widget.onPublished!();
              }
            },
            child: const Text('Back to Dashboard'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Event' : 'Post New Event'),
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
                _label('Event Title'),
                TextField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Enter event title',
                  ),
                ),
                const SizedBox(height: 14),

                _label('Card Accent Color'),
                Row(
                  children: [
                    _themeChip('purple', 'Purple', AppColors.primary),
                    const SizedBox(width: 8),
                    _themeChip('teal', 'Teal', AppColors.teal),
                    const SizedBox(width: 8),
                    _themeChip('amber', 'Amber', AppColors.amber),
                    const SizedBox(width: 8),
                    _themeChip('green', 'Green', AppColors.green),
                  ],
                ),
                const SizedBox(height: 14),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text(
                      'Event Level',
                      style:
                          TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      'Auto merit points',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: EventLevel.values.map((lvl) {
                    final selected = _level == lvl;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                            right: lvl == EventLevel.national ? 0 : 8),
                        child: GestureDetector(
                          onTap: () => setState(() => _level = lvl),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color:
                                  selected ? AppColors.primary : AppColors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.border,
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  lvl.label,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: selected
                                        ? AppColors.white
                                        : AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  '+${lvl.meritPoints} pts',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: selected
                                        ? AppColors.goldSoft
                                        : AppColors.goldText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Date'),
                          GestureDetector(
                            onTap: _pickDate,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 13),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(_formatDate(_selectedDate),
                                      style: const TextStyle(fontSize: 13)),
                                  const Icon(Icons.calendar_today_outlined,
                                      size: 16, color: AppColors.textMuted),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Time'),
                          GestureDetector(
                            onTap: _pickTime,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 13),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(_formatTime(_selectedTime),
                                      style: const TextStyle(fontSize: 13)),
                                  const Icon(Icons.access_time_rounded,
                                      size: 16, color: AppColors.textMuted),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                _label('Category'),
                DropdownButtonFormField<String>(
                  value: _category,
                  items: const [
                    'Talk',
                    'Competition',
                    'Club Activity',
                    'Programme'
                  ]
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _category = v);
                  },
                ),
                const SizedBox(height: 14),

                _label('Venue'),
                TextField(
                  controller: _venueCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Enter hall, room, or building name',
                  ),
                ),
                const SizedBox(height: 14),

                _label('Description'),
                TextField(
                  controller: _descCtrl,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    hintText: 'Enter event details and registration info',
                  ),
                ),
              ],
            ),
          ),

          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            decoration: const BoxDecoration(
              color: AppColors.white,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submit,
                child: Text(_isEditing
                    ? 'Save Event Changes'
                    : 'Publish Event & Send Alert'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _themeChip(String key, String label, Color dotColor) {
    final selected = _themeColor == key;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _themeColor = key),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
          decoration: BoxDecoration(
            color: selected ? AppColors.primarySoft : AppColors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? AppColors.primary : AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      );
}
