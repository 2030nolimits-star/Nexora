import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/user_data.dart';
import '../models/calendar_event.dart';

class CalendarScreen extends StatefulWidget {
  final UserData userData;
  final VoidCallback onUpdate;

  const CalendarScreen({
    super.key,
    required this.userData,
    required this.onUpdate,
  });

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  List<CalendarEvent> _getEventsForDay(DateTime day) {
    return widget.userData.calendarEvents.where((event) {
      final eventDate = DateTime.parse(event.date);
      return isSameDay(eventDate, day);
    }).toList();
  }

  bool isSameDay(DateTime? a, DateTime? b) {
    if (a == null || b == null) return false;
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  void _onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    setState(() {
      _selectedDay = selectedDay;
      _focusedDay = focusedDay; // update focused day as well
    });
  }

  Future<void> _showAddEventDialog() async {
    await showDialog(
      context: context,
      builder: (context) => _EventDialog(
        userData: widget.userData,
        onUpdate: widget.onUpdate,
        initialDate: _selectedDay,
      ),
    );
    setState(() {});
  }

  void _showEventsBottomSheet(DateTime day) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF141419),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final events = _getEventsForDay(day);
            return Container(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[700],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Events for ${DateFormat('MMMM d, yyyy').format(day)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (events.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Center(
                        child: Text(
                          'No events',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: ListView.builder(
                        itemCount: events.length,
                        itemBuilder: (context, index) {
                          final event = events[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            color: const Color(0xFF1A1A1F),
                            child: ListTile(
                              leading: _getCategoryIcon(event.eventType),
                              title: Text(
                                event.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                '${event.time} • ${event.description ?? "No description"}',
                              ),
                              trailing: IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () {
                                  // Update main state
                                  setState(() {
                                    widget.userData.calendarEvents.remove(
                                      event,
                                    );
                                    widget.onUpdate();
                                  });
                                  // Update modal state
                                  setModalState(() {});
                                },
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateUtils.getDaysInMonth(
      _focusedDay.year,
      _focusedDay.month,
    );
    final firstDayOfMonth = DateTime(_focusedDay.year, _focusedDay.month, 1);

    // Adjust for grid start
    final int startingEmptyCells =
        (firstDayOfMonth.weekday) % 7; // If 1(Mon), skip 1 cell (Sun).

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Calendar',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      'Manage events and get notifications',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: _showAddEventDialog,
                  icon: const Icon(Icons.add, size: 20),
                  label: const Text(
                    'Add Event',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFBF40BF),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                ),
              ],
            ),
          ),

          // Month Navigation
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('MMMM yyyy').format(_focusedDay),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left),
                      onPressed: () {
                        setState(() {
                          _focusedDay = DateTime(
                            _focusedDay.year,
                            _focusedDay.month - 1,
                          );
                        });
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right),
                      onPressed: () {
                        setState(() {
                          _focusedDay = DateTime(
                            _focusedDay.year,
                            _focusedDay.month + 1,
                          );
                        });
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Days of week
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text('Sun', style: TextStyle(color: Colors.grey)),
                Text('Mon', style: TextStyle(color: Colors.grey)),
                Text('Tue', style: TextStyle(color: Colors.grey)),
                Text('Wed', style: TextStyle(color: Colors.grey)),
                Text('Thu', style: TextStyle(color: Colors.grey)),
                Text('Fri', style: TextStyle(color: Colors.grey)),
                Text('Sat', style: TextStyle(color: Colors.grey)),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Calendar Grid
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                childAspectRatio: 1.0,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: 42, // Fix to 6 rows to handle all months
              itemBuilder: (context, index) {
                final int dayOffset = index - startingEmptyCells;
                if (dayOffset < 0 || dayOffset >= daysInMonth) {
                  return Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F0F13),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  );
                }

                final DateTime dayTimestamp = DateTime(
                  _focusedDay.year,
                  _focusedDay.month,
                  dayOffset + 1,
                );
                final bool isSelected = isSameDay(_selectedDay, dayTimestamp);
                final bool isToday = isSameDay(DateTime.now(), dayTimestamp);

                final events = _getEventsForDay(dayTimestamp);

                return GestureDetector(
                  onTap: () {
                    _onDaySelected(dayTimestamp, _focusedDay);
                    _showEventsBottomSheet(dayTimestamp);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF2A2A2F)
                          : const Color(0xFF141419),
                      borderRadius: BorderRadius.circular(8),
                      border: isToday
                          ? Border.all(
                              color: const Color(0xFF9333EA),
                              width: 1.5,
                            )
                          : Border.all(color: Colors.white10),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          top: 8,
                          left: 8,
                          child: Text(
                            '${dayOffset + 1}',
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.grey,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                        if (events.isNotEmpty)
                          Positioned(
                            bottom: 6,
                            right: 6,
                            child: Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Color(0xFF9333EA),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _getCategoryIcon(String type) {
    switch (type) {
      case 'meeting':
        return const Icon(Icons.people, color: Colors.blue);
      case 'event':
        return const Icon(Icons.event, color: Colors.purple);
      case 'deadline':
        return const Icon(Icons.timer, color: Colors.red);
      case 'reminder':
        return const Icon(Icons.notifications, color: Colors.amber);
      default:
        return const Icon(Icons.event, color: Colors.purple);
    }
  }
}

class _EventDialog extends StatefulWidget {
  final UserData userData;
  final VoidCallback onUpdate;
  final DateTime? initialDate;

  const _EventDialog({
    required this.userData,
    required this.onUpdate,
    this.initialDate,
  });

  @override
  State<_EventDialog> createState() => _EventDialogState();
}

class _EventDialogState extends State<_EventDialog> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _locationController = TextEditingController();
  DateTime _date = DateTime.now();
  TimeOfDay _time = TimeOfDay.now();
  String _type = 'event';

  @override
  void initState() {
    super.initState();
    if (widget.initialDate != null) {
      _date = widget.initialDate!;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Colors.white.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      backgroundColor: const Color(0xFF111111),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.7,
        constraints: const BoxConstraints(maxWidth: 900),
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Create New Event',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Fill in the details for your event',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 32),
            SingleChildScrollView(
              child: Column(
                children: [
                  // Row 1: Title and Type
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _titleController,
                          decoration: _inputDecoration('Title', 'Event title'),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _type,
                          dropdownColor: const Color(0xFF1A1A1A),
                          items: ['meeting', 'event', 'deadline', 'reminder']
                              .map((t) {
                                return DropdownMenuItem(
                                  value: t,
                                  child: Text(
                                    t.toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Colors.white,
                                    ),
                                  ),
                                );
                              })
                              .toList(),
                          onChanged: (v) => setState(() => _type = v!),
                          decoration: _inputDecoration('Type', ''),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Row 2: Date and Time
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final d = await showDatePicker(
                              context: context,
                              initialDate: _date,
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2030),
                            );
                            if (d != null) setState(() => _date = d);
                          },
                          child: InputDecorator(
                            decoration: _inputDecoration('Date', ''),
                            child: Text(
                              DateFormat('dd-MM-yyyy').format(_date),
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final t = await showTimePicker(
                              context: context,
                              initialTime: _time,
                            );
                            if (t != null) setState(() => _time = t);
                          },
                          child: InputDecorator(
                            decoration: _inputDecoration('Time', ''),
                            child: Text(
                              _time.format(context),
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: TextField(
                          controller: _locationController,
                          decoration: _inputDecoration(
                            'Location',
                            'Event location',
                          ),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Row 3: Description (full width)
                  TextField(
                    controller: _descController,
                    decoration: _inputDecoration(
                      'Description',
                      'Event details',
                    ),
                    maxLines: 3,
                    style: const TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 15,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _saveEvent,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFBF40BF),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Create Event',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, String hint) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: const Color(0xFF1F1F23),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      floatingLabelBehavior: FloatingLabelBehavior.always,
    );
  }

  void _saveEvent() {
    if (_titleController.text.isEmpty) return;

    final event = CalendarEvent(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text,
      date: _date.toIso8601String().split('T')[0],
      time: '${_time.hour}:${_time.minute.toString().padLeft(2, '0')}',
      eventType: _type,
      description: _descController.text,
      location: _locationController.text,
    );

    widget.userData.calendarEvents.add(event);
    widget.onUpdate();
    Navigator.pop(context);
  }
}
