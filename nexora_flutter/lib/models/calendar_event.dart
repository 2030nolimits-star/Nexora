class CalendarEvent {
  String id;
  String title;
  String date; // YYYY-MM-DD
  String time;
  String category; // General, Work, Personal, Important (Legacy)
  String eventType; // meeting, event, deadline, reminder
  String? description;
  String? location;
  bool notificationSent;

  CalendarEvent({
    required this.id,
    required this.title,
    required this.date,
    required this.time,
    this.category = 'General',
    this.eventType = 'event',
    this.description,
    this.location,
    this.notificationSent = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'date': date,
    'time': time,
    'category': category,
    'eventType': eventType,
    'description': description,
    'location': location,
    'notificationSent': notificationSent,
  };

  factory CalendarEvent.fromJson(Map<String, dynamic> json) => CalendarEvent(
    id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
    title: json['title'],
    date: json['date'],
    time: json['time'],
    category: json['category'] ?? 'General',
    eventType: json['eventType'] ?? 'event',
    description: json['description'],
    location: json['location'],
    notificationSent: json['notificationSent'] ?? false,
  );
}
