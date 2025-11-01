import 'package:flutter/material.dart';
import 'package:student_app/presentation/screens/calendar/calendar_screen.dart';
import 'package:student_app/presentation/screens/homework/homework_todo_screen.dart';
import 'package:student_app/presentation/screens/notices/notice_board_screen.dart';
import '../multimedia/chat_detail_screen.dart';

import '../../widgets/clean_category_filter.dart';
import '../../widgets/clean_feature_card.dart';

// Import the necessary screens for navigation
import '../attendance/attendance_screen.dart';
import '../timetable/timetable_screen.dart';
import '../../widgets/fees_card.dart';

import '../../widgets/exams_results_card.dart';
import '../support/support_screen.dart';

class ExploreScreen extends StatefulWidget {
  final VoidCallback? onVisible;

  const ExploreScreen({super.key, this.onVisible});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  bool _isSearching = false;
  late AnimationController _animationController;
  final List<Animation<double>> _cardAnimations = [];
  bool _hasPlayedInitialAnimation = false;

  @override
  bool get wantKeepAlive => true;

  final List<String> _categories = [
    'All',
    'Academic',
    'Communication',
    'Tools',
    'Reports'
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _setupAnimations();
  }

  // Public method to trigger animation when tab becomes visible
  void triggerAnimation() {
    if (mounted && _hasPlayedInitialAnimation) {
      _resetAnimations();
    }
  }

  void _setupAnimations() {
    _cardAnimations.clear();
    for (int i = 0; i < 12; i++) {
      final start = (i * 0.05).clamp(0.0, 0.6);
      final end = (start + 0.4).clamp(0.0, 1.0);
      _cardAnimations.add(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(start, end, curve: Curves.easeOutCubic),
        ),
      );
    }
  }

  void _resetAnimations() {
    _animationController.reset();
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _navigateToSection(BuildContext context, String title) {
    Widget screen;

    switch (title) {
      case 'Homework':
        screen = const HomeworkTodoScreen();
        break;
      case 'Fees':
        screen = const FeesScreen();
        break;
      case 'Multimedia':
        // Navigate directly to St. Theresa's College chat
        screen = const ChatDetailScreen(
          groupName: 'St. Theresa\'s College',
          avatarUrl: 'assets/images/school_logo.png',
          chatType: 'class',
        );
        break;
      case 'Academics':
        screen = const ExamsResultsScreen();
        break;
      case 'Attendance':
        screen = const AttendanceScreen();
        break;
      case 'Documents':
        screen = Scaffold(
          appBar: AppBar(title: const Text('Documents')),
          body: const Center(child: Text('Documents Coming Soon')),
        );
        break;
      case 'Time Table':
        screen = const TimetableScreen();
        break;
      case 'Support':
        screen = const SupportScreen();
        break;
      case 'Notice Board':
        screen = const NoticeBoardScreen();
        break;
      case 'Calendar':
        screen = const CalendarScreen();
        break;
      case 'Library':
      case 'Reports':
        screen = Scaffold(
          appBar: AppBar(title: Text(title)),
          body: Center(child: Text('$title Coming Soon')),
        );
        break;
      default:
        return;
    }

    if (mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (context) => screen),
      );
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      // Implement search logic here
    });
  }

  void _onCategorySelected(String category) {
    setState(() {
      _selectedCategory = category;
    });
    _resetAnimations();
  }

  List<Map<String, dynamic>> get _filteredItems {
    final allItems = [
      {
        'title': 'Attendance',
        'subtitle': 'Track your daily attendance',
        'iconAsset': 'assets/icons/glass_attendance.png',
        'color': const Color(0xFF6366F1),
        'category': 'Academic',
        'isNew': false,
        'stats': '92% this month',
        'onTap': () => _navigateToSection(context, 'Attendance'),
      },
      {
        'title': 'Calendar',
        'subtitle': 'View events and schedules',
        'iconAsset': 'assets/icons/glass_calendar.png',
        'color': const Color(0xFF06B6D4),
        'category': 'Academic',
        'isNew': false,
        'stats': '5 events today',
        'onTap': () => _navigateToSection(context, 'Calendar'),
      },
      {
        'title': 'Fees',
        'subtitle': 'Manage fee payments',
        'iconAsset': 'assets/icons/fees.png',
        'color': const Color(0xFF10B981),
        'category': 'Tools',
        'isNew': false,
        'stats': '2 pending',
        'onTap': () => _navigateToSection(context, 'Fees'),
      },
      {
        'title': 'Homework',
        'subtitle': 'View and submit assignments',
        'iconAsset': 'assets/icons/homework.png',
        'color': const Color(0xFFF59E0B),
        'category': 'Academic',
        'isNew': false,
        'stats': '3 due soon',
        'onTap': () => _navigateToSection(context, 'Homework'),
      },
      {
        'title': 'Multimedia',
        'subtitle': 'View shared photos & videos',
        'iconAsset': 'assets/icons/multimedia.png',
        'color': const Color(0xFF8B5CF6),
        'category': 'Communication',
        'isNew': false,
        'stats': '12 unread',
        'onTap': () => _navigateToSection(context, 'Multimedia'),
      },
      {
        'title': 'Notice Board',
        'subtitle': 'Important announcements',
        'iconAsset': 'assets/icons/glass_noticeboard.png',
        'color': const Color(0xFF3B82F6),
        'category': 'Communication',
        'isNew': false,
        'stats': '2 new notices',
        'onTap': () => _navigateToSection(context, 'Notice Board'),
      },
      {
        'title': 'Academics',
        'subtitle': 'View academic results and grades',
        'iconAsset': 'assets/icons/exams.png',
        'color': const Color(0xFF14B8A6),
        'category': 'Academic',
        'isNew': false,
        'stats': 'A+ average',
        'onTap': () => _navigateToSection(context, 'Academics'),
      },
      {
        'title': 'Time Table',
        'subtitle': 'View class schedule',
        'iconAsset': 'assets/icons/timtable1.png',
        'color': const Color(0xFF3B82F6),
        'category': 'Academic',
        'isNew': false,
        'stats': 'Next: Physics',
        'onTap': () => _navigateToSection(context, 'Time Table'),
      },
      {
        'title': 'Library',
        'subtitle': 'Access digital resources',
        'iconAsset': 'assets/icons/glass_library.png',
        'color': const Color(0xFF6366F1),
        'category': 'Academic',
        'isNew': false,
        'stats': '50+ books',
        'onTap': () => _navigateToSection(context, 'Library'),
      },
      {
        'title': 'Support',
        'subtitle': 'Get help and assistance',
        'iconAsset': 'assets/icons/support.png',
        'color': const Color(0xFF06B6D4),
        'category': 'Tools',
        'isNew': false,
        'stats': '24/7 available',
        'onTap': () => _navigateToSection(context, 'Support'),
      },
      {
        'title': 'Reports',
        'subtitle': 'Generate detailed reports',
        'iconAsset': 'assets/icons/glass_reports.png',
        'color': const Color(0xFFF59E0B),
        'category': 'Reports',
        'isNew': false,
        'stats': '15 reports',
        'onTap': () => _navigateToSection(context, 'Reports'),
      },
      {
        'title': 'Documents',
        'subtitle': 'Access your files',
        'iconAsset': 'assets/icons/document.png',
        'color': const Color(0xFFF43F5E),
        'category': 'Tools',
        'isNew': false,
        'stats': '5 files',
        'onTap': () => _navigateToSection(context, 'Documents'),
      },
    ];

    if (_selectedCategory == 'All') return allItems;
    return allItems
        .where((item) => item['category'] == _selectedCategory)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    final theme = Theme.of(context);
    final filteredItems = _filteredItems;

    // Only play animation on first build or when explicitly triggered
    if (!_hasPlayedInitialAnimation) {
      _hasPlayedInitialAnimation = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _animationController.forward();
        }
      });
    }

    return Scaffold(
      // --- FIX: Changed color to use the main theme background ---
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: CustomScrollView(
          physics: const ClampingScrollPhysics(),
          cacheExtent: 1000,
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (!_isSearching) ...[
                          Text(
                            'Explore',
                            style: theme.textTheme.headlineLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.5,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.search, size: 28),
                            onPressed: () {
                              setState(() {
                                _isSearching = true;
                              });
                            },
                          ),
                        ] else
                          Expanded(
                            child: Container(
                              height: 48,
                              decoration: BoxDecoration(
                                color: theme.brightness == Brightness.dark
                                    ? const Color(0xFF2A2A2A)
                                    : Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.arrow_back),
                                    onPressed: () {
                                      setState(() {
                                        _isSearching = false;
                                        _searchController.clear();
                                      });
                                    },
                                  ),
                                  Expanded(
                                    child: TextField(
                                      controller: _searchController,
                                      autofocus: true,
                                      cursorColor: Colors.grey.shade400,
                                      onChanged: _onSearchChanged,
                                      decoration: InputDecoration(
                                        hintText: 'Search features...',
                                        hintStyle: TextStyle(
                                          color: theme.colorScheme.onSurface
                                              .withValues(alpha: 0.5),
                                          fontSize: 17,
                                        ),
                                        border: InputBorder.none,
                                        enabledBorder: InputBorder.none,
                                        focusedBorder: InputBorder.none,
                                        contentPadding: EdgeInsets.zero,
                                        isDense: true,
                                        filled: false,
                                      ),
                                      style: const TextStyle(fontSize: 17),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (!_isSearching) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Discover all the amazing features',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.7),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 4),
                    ],
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: CleanCategoryFilter(
                  categories: _categories,
                  selectedCategory: _selectedCategory,
                  onCategorySelected: _onCategorySelected,
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.85,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (index >= filteredItems.length) return null;
                    final item = filteredItems[index];
                    final animation = index < _cardAnimations.length
                        ? _cardAnimations[index]
                        : _cardAnimations.last;

                    return AnimatedBuilder(
                      animation: animation,
                      builder: (context, child) {
                        final slideValue =
                            Curves.easeOutCubic.transform(animation.value);
                        final scaleValue = 0.8 + (0.2 * slideValue);

                        return Transform.translate(
                          offset: Offset(0, 50 * (1 - slideValue)),
                          child: Transform.scale(
                            scale: scaleValue,
                            child: Opacity(
                              opacity: animation.value,
                              child: child,
                            ),
                          ),
                        );
                      },
                      child: CleanFeatureCard(
                        title: item['title'],
                        subtitle: item['subtitle'],
                        icon: item['icon'],
                        iconAsset: item['iconAsset'],
                        color: item['color'],
                        isNew: item['isNew'] ?? false,
                        stats: item['stats'],
                        onTap: item['onTap'],
                      ),
                    );
                  },
                  childCount: filteredItems.length,
                  addAutomaticKeepAlives: false,
                  addRepaintBoundaries: false,
                ),
              ),
            ),
            if (filteredItems.isEmpty)
              SliverToBoxAdapter(
                child: Container(
                  height: 300,
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.search_off_rounded,
                        size: 64,
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.3),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No items found',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Try adjusting your search or category filter',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.6),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
