// lib/presentation/screens/dashboard/dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:student_app/presentation/screens/auth/account_switched_screen.dart';
import 'package:student_app/presentation/screens/dashboard/home_screen.dart';
import 'package:student_app/presentation/screens/dashboard/profile_screen.dart';
import 'package:student_app/presentation/screens/explore/explore_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;
  final GlobalKey _exploreKey = GlobalKey();

  Map<String, String> _selectedStudent = {
    'name': 'Pratibha',
    'class': 'X B',
    'avatarUrl':
        'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?q=80&w=1888&auto=format&fit=crop&ixlib-rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D'
  };
  int _unreadNotifications = 0;

  final List<Map<String, String>> _students = [
    {
      'name': 'Pratibha',
      'class': 'X B',
      'avatarUrl': 'assets/images/female.png'
    },
    {
      'name': 'Aman Khanna',
      'class': 'X B',
      'avatarUrl': 'assets/images/male.png'
    },
    {
      'name': 'Aryan Khanna',
      'class': 'VI B',
      'avatarUrl': 'assets/images/male.png'
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadSelectedStudent();
    _updateNotificationCount();
    _requestStoragePermissionOnStartup();
  }

  Future<void> _requestStoragePermissionOnStartup() async {
    var status = await Permission.storage.status;
    if (status.isDenied) {
      await Permission.storage.request();
    }
  }

  Future<void> _loadSelectedStudent() async {
    final prefs = await SharedPreferences.getInstance();
    final selectedName = prefs.getString('selectedAccountName');
    final selectedClass = prefs.getString('selectedAccountClass');
    final selectedAvatarUrl = prefs.getString('selectedAccountAvatarUrl');

    if (selectedName != null &&
        selectedClass != null &&
        selectedAvatarUrl != null) {
      final matchingStudent = _students.firstWhere(
        (student) => student['name'] == selectedName,
        orElse: () => {
          'name': selectedName,
          'class': selectedClass,
          'avatarUrl': selectedAvatarUrl
        },
      );
      if (mounted) setState(() => _selectedStudent = matchingStudent);
    } else {
      if (mounted) setState(() => _selectedStudent = _students.first);
    }
  }

  void _updateNotificationCount() {
    setState(() => _unreadNotifications = 6);
  }

  Future<void> _switchAccount(Map<String, String> student) async {
    if (_selectedStudent == student) return;
    if (!mounted) return;
    setState(() => _selectedStudent = student);
    await Future.delayed(const Duration(milliseconds: 50));
    if (!mounted) return;
    await Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) =>
            AccountSwitchedScreen(studentName: student['name']!),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconAndTextColor =
        theme.brightness == Brightness.dark ? Colors.white : Colors.black87;

    // --- FIX: The conflicting code that set the nav bar color has been removed ---
    // The color is now handled globally and correctly in main.dart
    // --- END OF FIX ---

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      bottomNavigationBar: Theme(
        data: theme.copyWith(
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          navigationBarTheme: NavigationBarThemeData(
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return TextStyle(
                    color: Colors.blue.withValues(alpha: 0.8),
                    fontWeight: FontWeight.bold);
              }
              return TextStyle(color: iconAndTextColor.withValues(alpha: 0.7));
            }),
            iconTheme: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return IconThemeData(color: iconAndTextColor, size: 24);
              }
              return IconThemeData(
                  color: iconAndTextColor.withValues(alpha: 0.7), size: 24);
            }),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() => _currentIndex = index);
            _pageController.jumpToPage(index);
          },
          indicatorColor: Colors.blue.withValues(alpha: 0.15),
          indicatorShape: const StadiumBorder(),
          backgroundColor: theme.brightness == Brightness.dark
              ? const Color(0xFF1E1F21)
              : const Color(0xFFF0F3F8),
          height: 70,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: [
            NavigationDestination(
              icon: ColorFiltered(
                colorFilter: ColorFilter.mode(
                  iconAndTextColor.withValues(alpha: 0.7),
                  BlendMode.srcIn,
                ),
                child: Image.asset(
                  'assets/icons/home_outlined.png',
                  width: 24,
                  height: 24,
                ),
              ),
              selectedIcon: ColorFiltered(
                colorFilter: ColorFilter.mode(
                  iconAndTextColor,
                  BlendMode.srcIn,
                ),
                child: Image.asset(
                  'assets/icons/home_filled.png',
                  width: 24,
                  height: 24,
                ),
              ),
              label: 'Home',
            ),
            const NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore),
              label: 'Explore',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          PageView(
            controller: _pageController,
            physics: const ClampingScrollPhysics(),
            onPageChanged: (index) {
              setState(() => _currentIndex = index);
              // Trigger animation when navigating to Explore tab
              if (index == 1 && _exploreKey.currentState != null) {
                (_exploreKey.currentState as dynamic).triggerAnimation();
              }
            },
            children: [
              DashboardHomeScreen(
                selectedStudent: _selectedStudent,
                students: _students,
                onSwitchAccount: _switchAccount,
                unreadNotifications: _unreadNotifications,
              ),
              ExploreScreen(key: _exploreKey),
              ProfileScreen(
                selectedStudent: _selectedStudent,
                students: _students,
                onSwitchAccount: _switchAccount,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
