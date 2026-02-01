import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/user_data.dart';
import 'auth_screen.dart';
import 'dashboard_screen.dart';
import 'todo_screen.dart';
import 'calendar_screen.dart';
import 'notes_screen.dart';
import 'bookmarks_screen.dart';
import 'courses_screen.dart';
import 'projects_screen.dart';
import 'skills_screen.dart';
import 'cv_enhancer_screen.dart';
import 'weekly_summary_screen.dart';

class MainScreen extends StatefulWidget {
  final String email;
  const MainScreen({super.key, required this.email});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  UserData userData = UserData.empty();

  @override
  void initState() {
    super.initState();
    loadUserData();
    loadUserAccount();
  }

  Future<void> loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final dataString = prefs.getString('nexoraData_\${widget.email}');

    if (dataString != null) {
      setState(() {
        userData = UserData.fromJson(json.decode(dataString));
      });
    }
  }

  Future<void> loadUserAccount() async {
    final prefs = await SharedPreferences.getInstance();
    final accountData = prefs.getString('user_\${widget.email}');
    if (accountData != null) {
      final account = json.decode(accountData);
      if (account['skills'] != null) {
        if (userData.skills.isEmpty) {
          // Only if empty
          setState(() {
            userData.skills = List<String>.from(account['skills']);
          });
          await saveUserData();
        }
      }
    }
  }

  Future<void> saveUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'nexoraData_\${widget.email}',
      json.encode(userData.toJson()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF581C87), Color(0xFF9D174D), Color(0xFF1E3A8A)],
            ),
          ),
        ),
        title: Row(
          children: [
            const Icon(Icons.flash_on, color: Color(0xFFEC4899)),
            const SizedBox(width: 8),
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [
                  Color(0xFFC4B5FD),
                  Color(0xFFF9A8D4),
                  Color(0xFF93C5FD),
                ],
              ).createShader(bounds),
              child: const Text(
                'Nexora',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.yellow.shade600.withValues(alpha: 0.2),
                  Colors.orange.shade600.withValues(alpha: 0.2),
                ],
              ),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Colors.yellow.shade400.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.emoji_events,
                  color: Color(0xFFFBBF24),
                  size: 20,
                ),
                const SizedBox(width: 4),
                Text(
                  '\${userData.badges.length}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.analytics_outlined, color: Colors.white),
            tooltip: 'Weekly Summary',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => WeeklySummaryScreen(userData: userData),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const AuthScreen()),
              );
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          DashboardScreen(userData: userData),
          TodoScreen(
            userData: userData,
            onUpdate: () {
              saveUserData();
              setState(() {});
            },
          ),
          CalendarScreen(
            userData: userData,
            onUpdate: () {
              saveUserData();
              setState(() {});
            },
          ),
          NotesScreen(
            userData: userData,
            onUpdate: () {
              saveUserData();
              setState(() {});
            },
          ),
          BookmarksScreen(
            userData: userData,
            onUpdate: () {
              saveUserData();
              setState(() {});
            },
          ),
          CoursesScreen(
            userData: userData,
            onUpdate: () {
              saveUserData();
              setState(() {});
            },
          ),
          ProjectsScreen(
            userData: userData,
            onUpdate: () {
              saveUserData();
              setState(() {});
            },
          ),
          SkillsScreen(
            userData: userData,
            onUpdate: () {
              saveUserData();
              setState(() {});
            },
          ),
          CVEnhancerScreen(userData: userData),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1A1A1F), Color(0xFF0A0A0F)],
          ),
          border: Border(top: BorderSide(color: Color(0xFF2A2A2F))),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) => setState(() => _selectedIndex = index),
          backgroundColor: Colors.transparent,
          selectedItemColor: const Color(0xFF9333EA),
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.check_box),
              label: 'Todos',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today),
              label: 'Calendar',
            ),
            BottomNavigationBarItem(icon: Icon(Icons.note), label: 'Notes'),
            BottomNavigationBarItem(
              icon: Icon(Icons.bookmark),
              label: 'Bookmarks',
            ),
            BottomNavigationBarItem(icon: Icon(Icons.school), label: 'Courses'),
            BottomNavigationBarItem(
              icon: Icon(Icons.folder),
              label: 'Projects',
            ),
            BottomNavigationBarItem(icon: Icon(Icons.work), label: 'Skills'),
            BottomNavigationBarItem(icon: Icon(Icons.description), label: 'CV'),
          ],
        ),
      ),
    );
  }
}
