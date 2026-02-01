import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import '../models/user_data.dart';
import '../models/todo.dart';

class TodoScreen extends StatefulWidget {
  final UserData userData;
  final VoidCallback onUpdate;

  const TodoScreen({super.key, required this.userData, required this.onUpdate});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  @override
  void initState() {
    super.initState();
    _initializeNotifications();
    _updateStreak();
  }

  Future<void> _initializeNotifications() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    const settings = InitializationSettings(android: android, iOS: ios);
    await _notifications.initialize(settings);
    tz.initializeTimeZones();
  }

  void _updateStreak() {
    final today = DateTime.now();
    final lastCompleted = widget.userData.streaks['lastTodoDate'] as String?;
    if (lastCompleted != null) {
      final lastDate = DateTime.parse(lastCompleted);
      final daysDiff = today.difference(lastDate).inDays;
      if (daysDiff == 1) {
        widget.userData.streaks['todos'] =
            (widget.userData.streaks['todos'] ?? 0) + 1;
      } else if (daysDiff > 1) {
        widget.userData.streaks['todos'] = 0;
      }
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onUpdate();
    });
  }

  Future<List<String>> _getGeminiSuggestions() async {
    try {
      final model = GenerativeModel(
        model: 'gemini-pro',
        apiKey: 'AIzaSyDtru3Uau98GQyJwOoAXROYzXSMuS_TbsM',
      );
      final prompt =
          'Suggest 9 productive tasks for today. Return only the tasks, one per line, no numbering.';
      final response = await model.generateContent([Content.text(prompt)]);
      return response.text
              ?.split('\n')
              .where((s) => s.trim().isNotEmpty)
              .take(5)
              .toList() ??
          [];
    } catch (e) {
      return [
        'Complete project documentation',
        'Review code changes',
        'Plan next sprint',
        'Update portfolio',
        'Learn new technology',
      ];
    }
  }

  Future<void> _showAddTodoDialog() async {
    final textController = TextEditingController();
    String priority = 'medium';
    bool reminder = false;
    DateTime? reminderTime;
    DateTime? deadline;

    // Show loading or just suggestions as they come? For now we await but it blocks UI.
    // Better to use FutureBuilder inside dialog but keeping it simple as per original code for now.
    // Actually original code awaited it _before_ showing dialog? Yes.
    List<String> suggestions = [];
    try {
      suggestions = await _getGeminiSuggestions();
    } catch (_) {}

    if (!mounted) return;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: Colors.white.withValues(alpha: 0.1),
              width: 1,
            ),
          ),
          backgroundColor: const Color(0xFF111111),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.65,
            constraints: const BoxConstraints(maxWidth: 800),
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Add Today\'s Task',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Create a new task with priority, deadline and reminders',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 32),
                SingleChildScrollView(
                  child: Column(
                    children: [
                      // Row 1: Todo text and Priority
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextField(
                              controller: textController,
                              decoration: const InputDecoration(
                                labelText: 'Task',
                                hintText: 'What needs to be done?',
                              ),
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: priority,
                              dropdownColor: const Color(0xFF1A1A1A),
                              items: ['low', 'medium', 'high']
                                  .map(
                                    (p) => DropdownMenuItem(
                                      value: p,
                                      child: Text(
                                        p.toUpperCase(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) =>
                                  setDialogState(() => priority = v!),
                              decoration: const InputDecoration(
                                labelText: 'Priority',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // Row 2: Deadline
                      InkWell(
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(
                              const Duration(days: 365),
                            ),
                          );
                          if (date != null) {
                            setDialogState(() {
                              deadline = date;
                            });
                          }
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Deadline',
                            prefixIcon: Icon(
                              Icons.calendar_today,
                              color: Colors.white70,
                            ),
                          ),
                          child: Text(
                            deadline == null
                                ? 'Select deadline (optional)'
                                : DateFormat('MMM dd, yyyy').format(deadline!),
                            style: TextStyle(
                              color: deadline == null
                                  ? Colors.grey[600]
                                  : Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Row 3: Reminder checkbox and time
                      Row(
                        children: [
                          Checkbox(
                            value: reminder,
                            onChanged: (v) =>
                                setDialogState(() => reminder = v ?? false),
                          ),
                          const Text(
                            'Set reminder',
                            style: TextStyle(color: Colors.white),
                          ),
                          if (reminder) ...[
                            const SizedBox(width: 20),
                            Expanded(
                              child: InkWell(
                                onTap: () async {
                                  final time = await showTimePicker(
                                    context: context,
                                    initialTime: TimeOfDay.now(),
                                  );
                                  if (time != null) {
                                    setDialogState(() {
                                      reminderTime = DateTime.now().copyWith(
                                        hour: time.hour,
                                        minute: time.minute,
                                      );
                                      if (reminderTime!.isBefore(
                                        DateTime.now(),
                                      )) {
                                        reminderTime = reminderTime!.add(
                                          const Duration(days: 1),
                                        );
                                      }
                                    });
                                  }
                                },
                                child: InputDecorator(
                                  decoration: const InputDecoration(
                                    labelText: 'Reminder Time',
                                  ),
                                  child: Text(
                                    reminderTime == null
                                        ? 'Select time'
                                        : DateFormat(
                                            'HH:mm',
                                          ).format(reminderTime!),
                                    style: TextStyle(
                                      color: reminderTime == null
                                          ? Colors.grey[600]
                                          : Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (suggestions.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'AI Suggestions:',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: suggestions
                              .map(
                                (s) => ActionChip(
                                  label: Text(
                                    s,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  ),
                                  backgroundColor: const Color(0xFF1A1A1A),
                                  side: BorderSide(
                                    color: Colors.white.withValues(alpha: 0.1),
                                  ),
                                  onPressed: () {
                                    textController.text = s;
                                  },
                                ),
                              )
                              .toList(),
                        ),
                      ],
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
                      onPressed: () {
                        if (textController.text.isNotEmpty) {
                          final todo = Todo(
                            id: DateTime.now().millisecondsSinceEpoch,
                            text: textController.text,
                            completed: false,
                            priority: priority,
                            reminder: reminder,
                            time: reminderTime?.toIso8601String(),
                            deadline: deadline?.toIso8601String(),
                          );
                          setState(() {
                            widget.userData.todos.add(todo);
                            widget.onUpdate();
                          });
                          if (reminder && reminderTime != null) {
                            _scheduleNotification(
                              todo.id,
                              textController.text,
                              reminderTime!,
                            );
                          }
                          Navigator.pop(context);
                        }
                      },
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
                        'Add Task',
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
        ),
      ),
    );
  }

  Future<void> _scheduleNotification(int id, String text, DateTime time) async {
    await _notifications.zonedSchedule(
      id,
      'Todo Reminder',
      text,
      tz.TZDateTime.from(time, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails('todo_channel', 'Todo Reminders'),
        iOS: DarwinNotificationDetails(),
      ),
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final streak = widget.userData.streaks['todos'] ?? 0;
    // ignore: unused_local_variable
    final completedToday = widget.userData.todos
        .where((t) => t.completed)
        .length;

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Today\'s Tasks',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF9333EA), Color(0xFFEC4899)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '🔥 $streak day streak',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...widget.userData.todos.reversed.map((todo) {
            // Show newest first? Or priority? default map is insertion order. reversed for newest.
            final index = widget.userData.todos.indexOf(todo);
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              color: const Color(0xFF1A1A1F),
              child: ListTile(
                leading: Checkbox(
                  value: todo.completed,
                  onChanged: (value) {
                    setState(() {
                      widget.userData.todos[index] = Todo(
                        id: todo.id,
                        text: todo.text,
                        completed: value ?? false,
                        priority: todo.priority,
                        reminder: todo.reminder,
                        time: todo.time,
                        deadline: todo.deadline,
                        completedAt: value == true
                            ? DateTime.now().toIso8601String()
                            : null,
                      );
                      if (value == true) {
                        widget.userData.streaks['lastTodoDate'] = DateTime.now()
                            .toIso8601String();
                        _updateStreak();
                      }
                      widget.onUpdate();
                    });
                  },
                ),
                title: Text(
                  todo.text,
                  style: TextStyle(
                    decoration: todo.completed
                        ? TextDecoration.lineThrough
                        : null,
                    color: todo.completed ? Colors.grey : Colors.white,
                  ),
                ),
                subtitle: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getPriorityColor(
                          todo.priority,
                        ).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        todo.priority,
                        style: TextStyle(
                          color: _getPriorityColor(todo.priority),
                          fontSize: 10,
                        ),
                      ),
                    ),
                    if (todo.deadline != null) ...[
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.calendar_today,
                        size: 14,
                        color: Colors.blue,
                      ),
                      Text(
                        ' ${DateFormat('MMM dd').format(DateTime.parse(todo.deadline!))}',
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                    if (todo.reminder) ...[
                      const SizedBox(width: 8),
                      const Icon(Icons.alarm, size: 16, color: Colors.orange),
                      if (todo.time != null)
                        Text(
                          ' ${DateFormat('HH:mm').format(DateTime.parse(todo.time!))}',
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.grey,
                          ),
                        ),
                    ],
                  ],
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    setState(() {
                      widget.userData.todos.removeAt(index);
                      widget.onUpdate();
                    });
                  },
                ),
              ),
            );
          }),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddTodoDialog,
        backgroundColor: const Color(0xFFBF40BF),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add, size: 20),
        label: const Text(
          'Add Task',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        elevation: 0,
        extendedPadding: const EdgeInsets.symmetric(
          horizontal: 32,
          vertical: 16,
        ),
      ),
    );
  }
}
