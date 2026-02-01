import 'todo.dart';
import 'note.dart';
import 'bookmark.dart';
import 'course.dart';
import 'project.dart';
import 'calendar_event.dart';

class UserData {
  List<Todo> todos;
  List<Note> notes;
  List<Bookmark> bookmarks;
  List<Course> courses;
  List<Project> projects;
  List<String> skills;
  List<String> badges;
  List<CalendarEvent> calendarEvents;
  Map<String, dynamic> streaks;

  UserData({
    required this.todos,
    required this.notes,
    required this.bookmarks,
    required this.courses,
    required this.projects,
    required this.skills,
    required this.badges,
    required this.calendarEvents,
    required this.streaks,
  });

  factory UserData.empty() => UserData(
    todos: [],
    notes: [],
    bookmarks: [],
    courses: [],
    projects: [],
    skills: [],
    badges: [],
    calendarEvents: [],
    streaks: {'todos': 0, 'lastTodoDate': null},
  );

  Map<String, dynamic> toJson() => {
    'todos': todos.map((e) => e.toJson()).toList(),
    'notes': notes.map((e) => e.toJson()).toList(),
    'bookmarks': bookmarks.map((e) => e.toJson()).toList(),
    'courses': courses.map((e) => e.toJson()).toList(),
    'projects': projects.map((e) => e.toJson()).toList(),
    'skills': skills,
    'badges': badges,
    'calendarEvents': calendarEvents.map((e) => e.toJson()).toList(),
    'streaks': streaks,
  };

  factory UserData.fromJson(Map<String, dynamic> json) => UserData(
    todos:
        (json['todos'] as List?)?.map((e) => Todo.fromJson(e)).toList() ?? [],
    notes:
        (json['notes'] as List?)?.map((e) => Note.fromJson(e)).toList() ?? [],
    bookmarks:
        (json['bookmarks'] as List?)
            ?.map((e) => Bookmark.fromJson(e))
            .toList() ??
        [],
    courses:
        (json['courses'] as List?)?.map((e) => Course.fromJson(e)).toList() ??
        [],
    projects:
        (json['projects'] as List?)?.map((e) => Project.fromJson(e)).toList() ??
        [],
    skills: (json['skills'] as List?)?.cast<String>() ?? [],
    badges: (json['badges'] as List?)?.cast<String>() ?? [],
    calendarEvents:
        (json['calendarEvents'] as List?)
            ?.map((e) => CalendarEvent.fromJson(e))
            .toList() ??
        [],
    streaks: json['streaks'] ?? {'todos': 0, 'lastTodoDate': null},
  );
}
