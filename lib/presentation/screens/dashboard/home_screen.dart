// lib/presentation/screens/dashboard/home_screen.dart

import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/providers/dashboard_provider.dart';
import '../multimedia/chat_detail_screen.dart';
import '../notifications/notification_screen.dart';
import '../support/support_screen.dart';
import '../timetable/timetable_screen.dart';
import '../homework/homework_todo_screen.dart';
import '../calendar/calendar_screen.dart';
import '../../widgets/fees_card.dart';
import '../../widgets/exams_results_card.dart';

import '../../widgets/announcement_card.dart';
import '../../widgets/live_update_grid_item.dart';
import '../../widgets/manage_accounts_sheet.dart';
import '../../widgets/notice_detail_modal.dart';

class DashboardHomeScreen extends ConsumerStatefulWidget {
  final Map<String, String> selectedStudent;
  final List<Map<String, String>> students;
  final Future<void> Function(Map<String, String>) onSwitchAccount;
  final int unreadNotifications;

  const DashboardHomeScreen({
    super.key,
    required this.selectedStudent,
    required this.students,
    required this.onSwitchAccount,
    required this.unreadNotifications,
  });

  @override
  ConsumerState<DashboardHomeScreen> createState() =>
      _DashboardHomeScreenState();
}

class _DashboardHomeScreenState extends ConsumerState<DashboardHomeScreen> {
  final PageController _announcementController =
      PageController(viewportFraction: 0.9);
  int _announcementIndex = 0;
  String _greeting = '';
  Timer? _carouselTimer;

  @override
  void initState() {
    super.initState();
    _greeting = _getGreeting();
    _startCarouselTimer();
  }

  void _startCarouselTimer() {
    _carouselTimer?.cancel();
    _carouselTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_announcementController.hasClients) {
        final nextRaw = _announcementController.page ??
            _announcementController.initialPage.toDouble();
        int nextPage = nextRaw.round() + 1;
        final announcements = ref.read(announcementsProvider);
        if (nextPage >= announcements.length) {
          nextPage = 0;
        }
        _announcementController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return 'Good morning,';
    if (hour >= 12 && hour < 17) return 'Good afternoon,';
    if (hour >= 17 && hour < 21) return 'Good evening,';
    const alternativeGreetings = ['Welcome back,', 'Happy learning,'];
    return alternativeGreetings[Random().nextInt(alternativeGreetings.length)];
  }

  Future<void> _showManageAccountsSheet() async {
    final selectedStudent = await showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return ManageAccountsSheet(
          students: widget.students,
          selectedStudent: widget.selectedStudent,
        );
      },
    );

    if (selectedStudent != null && mounted) {
      await widget.onSwitchAccount(selectedStudent);
    }
  }

  void _navigateToCalendar() {
    if (mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => const CalendarScreen(),
        ),
      );
    }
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
      case 'Time Table':
        screen = const TimetableScreen();
        break;
      case 'Support':
        screen = const SupportScreen();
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

  @override
  void dispose() {
    _announcementController.dispose();
    _carouselTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final announcements = ref.watch(announcementsProvider);
    final liveUpdateItems = ref
        .watch(liveUpdateItemsProvider)
        .where((item) => item.title != 'Support')
        .toList();

    return Container(
      color: theme.scaffoldBackgroundColor,
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            ListView(
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.only(top: 100, bottom: 20),
              children: [
                SizedBox(
                  height: 160,
                  child: PageView.builder(
                    controller: _announcementController,
                    itemCount: announcements.length,
                    onPageChanged: (index) =>
                        setState(() => _announcementIndex = index),
                    itemBuilder: (context, index) {
                      final item = announcements[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: GestureDetector(
                          onTap: () {
                            NoticeDetailModal.show(
                              context,
                              category: item.category,
                              title: item.title,
                              date: item.date,
                              content: item.content,
                              iconAsset: item.iconAsset,
                            );
                          },
                          child: AnnouncementCard(
                            category: item.category,
                            title: item.title,
                            date: item.date,
                            iconAsset: item.iconAsset,
                            isPast: false,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(announcements.length, (index) {
                    final isActive = _announcementIndex == index;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: isActive ? 24 : 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: isActive
                            ? (isDarkMode ? Colors.white : Colors.black87)
                            : (isDarkMode
                                ? Colors.white.withValues(alpha: 0.2)
                                : Colors.grey.shade300),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Quick Links',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: Column(
                    children: [
                      // First row: Homework and Fees side by side
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Flexible(
                            flex: 4,
                            child: liveUpdateItems.isNotEmpty
                                ? LiveUpdateGridItem(
                                    title: liveUpdateItems[0].title,
                                    iconAsset: liveUpdateItems[0].iconAsset,
                                    notificationCount:
                                        liveUpdateItems[0].notificationCount,
                                    statusTag: liveUpdateItems[0].statusTag,
                                    onTap: () => _navigateToSection(
                                        context, liveUpdateItems[0].title),
                                  )
                                : const SizedBox.shrink(),
                          ),
                          const SizedBox(width: 20),
                          Flexible(
                            flex: 5,
                            child: liveUpdateItems.length > 1
                                ? LiveUpdateGridItem(
                                    title: liveUpdateItems[1].title,
                                    iconAsset: liveUpdateItems[1].iconAsset,
                                    notificationCount:
                                        liveUpdateItems[1].notificationCount,
                                    statusTag: liveUpdateItems[1].statusTag,
                                    onTap: () => _navigateToSection(
                                        context, liveUpdateItems[1].title),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // Second row: Multimedia full width
                      if (liveUpdateItems.length > 2)
                        AspectRatio(
                          aspectRatio: 2.2,
                          child: LiveUpdateGridItem(
                            title: liveUpdateItems[2].title,
                            iconAsset: liveUpdateItems[2].iconAsset,
                            notificationCount:
                                liveUpdateItems[2].notificationCount,
                            statusTag: liveUpdateItems[2].statusTag,
                            onTap: () => _navigateToSection(
                                context, liveUpdateItems[2].title),
                          ),
                        ),
                      // Remaining items: Academics and Time Table
                      if (liveUpdateItems.length > 3) ...[
                        const SizedBox(height: 20),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Academics - same size as Fees (flex: 5)
                            Flexible(
                              flex: 5,
                              child: LiveUpdateGridItem(
                                title: liveUpdateItems[3].title,
                                iconAsset: liveUpdateItems[3].iconAsset,
                                notificationCount:
                                    liveUpdateItems[3].notificationCount,
                                statusTag: liveUpdateItems[3].statusTag,
                                onTap: () => _navigateToSection(
                                    context, liveUpdateItems[3].title),
                              ),
                            ),
                            const SizedBox(width: 20),
                            // Time Table - same size as Homework (flex: 4)
                            if (liveUpdateItems.length > 4)
                              Flexible(
                                flex: 4,
                                child: LiveUpdateGridItem(
                                  title: liveUpdateItems[4].title,
                                  iconAsset: liveUpdateItems[4].iconAsset,
                                  notificationCount:
                                      liveUpdateItems[4].notificationCount,
                                  statusTag: liveUpdateItems[4].statusTag,
                                  onTap: () => _navigateToSection(
                                      context, liveUpdateItems[4].title),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                decoration: BoxDecoration(
                  // --- FIX: Changed color to match the main background ---
                  color: theme.scaffoldBackgroundColor,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(28.0),
                    bottomRight: Radius.circular(28.0),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: _showManageAccountsSheet,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          GestureDetector(
                            onTap: _navigateToCalendar,
                            child: Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isDarkMode
                                      ? Colors.white.withValues(alpha: 0.2)
                                      : Colors.black.withValues(alpha: 0.1),
                                  width: 1.5,
                                ),
                              ),
                              child: Center(
                                child: SvgPicture.asset(
                                  'assets/images/Calendar.svg',
                                  width: 24,
                                  height: 24,
                                  colorFilter: ColorFilter.mode(
                                    theme.colorScheme.onSurface,
                                    BlendMode.srcIn,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _greeting,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: theme.colorScheme.onSurface
                                      .withValues(alpha: 0.7),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Text(
                                    widget.selectedStudent['name']!,
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: isDarkMode
                                            ? Colors.white
                                                .withValues(alpha: 0.2)
                                            : Colors.black
                                                .withValues(alpha: 0.1),
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      size: 16,
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.6),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Stack(
                      children: [
                        IconButton(
                          icon: SvgPicture.asset(
                            'assets/images/notification.svg',
                            width: 28,
                            height: 28,
                            colorFilter: ColorFilter.mode(
                              theme.colorScheme.onSurface,
                              BlendMode.srcIn,
                            ),
                          ),
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (context) =>
                                    const NotificationScreen()),
                          ),
                        ),
                        if (widget.unreadNotifications > 0)
                          Positioned(
                            right: 12,
                            top: 12,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: Colors.redAccent,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                      ],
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
