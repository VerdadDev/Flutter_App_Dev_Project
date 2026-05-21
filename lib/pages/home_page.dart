import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../providers/task_provider.dart';
import '../providers/auth_provider.dart';
import '../routes/app_routes.dart';
import '../core/constants/app_colors.dart';
import '../widgets/dashboard/dashboard_card.dart';
import '../widgets/dashboard/weekly_progress_card.dart';
import '../widgets/dashboard/upcoming_tasks_card.dart';
import '../widgets/common/user_avatar.dart';
import '../widgets/task/task_card.dart';
import '../widgets/calendar/weekly_calendar.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String selectedCategory = "All";
  int _navIndex = 0;
  bool _isOnline = true;
  StreamSubscription? _connectivitySub;

  @override
  void initState() {
    super.initState();
    _connectivitySub = Connectivity().onConnectivityChanged.listen((results) {
      final online = results.any((r) => r != ConnectivityResult.none);
      if (!_isOnline && online) {
        context.read<TaskProvider>().syncToFirebase();
      }
      setState(() => _isOnline = online);
    });
  }

  @override
  void dispose() {
    _connectivitySub?.cancel();
    super.dispose();
  }

  final categories = ["All", "Schedule", "Assignment", "Activity", "Project"];

  final Map<String, Color> categoryColors = {
    "All": AppColors.primary,
    "Schedule": AppColors.schedule,
    "Assignment": AppColors.assignment,
    "Activity": AppColors.activity,
    "Project": AppColors.project,
  };

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    Widget currentTab;
    switch (_navIndex) {
      case 0:
        final provider = context.watch<TaskProvider>();
        if (provider.isLoading) {
          currentTab = const Center(child: CircularProgressIndicator());
        } else {
          currentTab = _buildHomeTab(context, provider, auth, provider.tasks);
        }
        break;
      case 1:
        final provider = context.watch<TaskProvider>();
        if (provider.isLoading) {
          currentTab = const Center(child: CircularProgressIndicator());
        } else {
          final tasks = selectedCategory == "All"
              ? provider.tasks
              : provider.getByCategory(selectedCategory);
          currentTab = _buildTasksTab(context, provider, tasks);
        }
        break;
      case 2:
        currentTab = _buildCalendarTab(context);
        break;
      default:
        currentTab = _buildProfileTab(context, auth);
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          if (!_isOnline)
            Container(
              width: double.infinity,
              color: const Color(0xFFFFA94D),
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.wifi_off_rounded, color: Colors.white, size: 14),
                  SizedBox(width: 6),
                  Text(
                    'You\'re offline — tasks are saved locally',
                    style: TextStyle(
                      color: Colors.white,
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          Expanded(child: currentTab),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
      floatingActionButton: _navIndex == 0 || _navIndex == 1
          ? FloatingActionButton(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.addTask),
              child: const Icon(Icons.add_rounded, size: 28),
            )
          : null,
    );
  }

  Widget _buildHomeTab(BuildContext context, TaskProvider provider, AuthProvider auth, List tasks) {
    final greeting = _getGreeting();
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 160,
          floating: false,
          pinned: true,
          automaticallyImplyLeading: false,
          backgroundColor: AppColors.primary,
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.primaryDark, AppColors.primary],
                ),
              ),
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(greeting, style: const TextStyle(color: Colors.white70, fontFamily: 'Nunito', fontSize: 14)),
                          Text(
                            auth.name.isNotEmpty ? auth.name : 'Student',
                            style: const TextStyle(color: Colors.white, fontFamily: 'Nunito', fontSize: 22, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () => setState(() => _navIndex = 3),
                        child: Container(
                          width: 44, height: 44,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.white.withOpacity(0.4), width: 1.5),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12.5),
                            child: UserAvatar(avatarPath: auth.avatarPath, size: 44, radius: 12.5),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          title: const Text('StudyList', style: TextStyle(color: Colors.white, fontFamily: 'Nunito', fontWeight: FontWeight.w800)),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Stats row
                Row(
                  children: [
                    _StatChip(
                      label: 'Total',
                      value: '${provider.tasks.length}',
                      color: AppColors.primary,
                      icon: Icons.list_alt_rounded,
                    ),
                    const SizedBox(width: 12),
                    _StatChip(
                      label: 'Done',
                      value: '${provider.tasks.where((t) => t.isDone).length}',
                      color: AppColors.accentGreen,
                      icon: Icons.check_circle_outline_rounded,
                    ),
                    const SizedBox(width: 12),
                    _StatChip(
                      label: 'Pending',
                      value: '${provider.tasks.where((t) => !t.isDone).length}',
                      color: AppColors.accentAmber,
                      icon: Icons.pending_outlined,
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                DashboardCard(title: "Week's Progress", child: const WeeklyProgressCard()),
                const SizedBox(height: 16),
                DashboardCard(title: "Upcoming Tasks", child: const UpcomingTasksCard()),
                const SizedBox(height: 16),
                DashboardCard(title: "Weekly Timeline", child: const WeeklyCalendar()),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTasksTab(BuildContext context, TaskProvider provider, List tasks) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Text('My Tasks', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 26)),
          ),
          const SizedBox(height: 16),
          // Category filter
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: categories.map((cat) {
                final isSelected = selectedCategory == cat;
                final color = categoryColors[cat] ?? AppColors.primary;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => selectedCategory = cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected ? color : Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: isSelected ? color : AppColors.border),
                      ),
                      child: Text(
                        cat,
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: isSelected ? Colors.white : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: tasks.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.task_alt_rounded, size: 64, color: AppColors.textDisabled),
                        const SizedBox(height: 12),
                        const Text('No tasks found', style: TextStyle(fontFamily: 'Nunito', color: AppColors.textSecondary, fontSize: 16)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                    itemCount: tasks.length,
                    itemBuilder: (_, i) => TaskCard(task: tasks[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarTab(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Calendar', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 26)),
            const SizedBox(height: 16),
            DashboardCard(title: 'This Week', child: const WeeklyCalendar()),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileTab(BuildContext context, AuthProvider auth) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 24),
            if (auth.avatarPath.isNotEmpty) ...[
              UserAvatar(avatarPath: auth.avatarPath, size: 90, radius: 28),
              const SizedBox(height: 16),
            ],
            Text(auth.name.isNotEmpty ? auth.name : 'Student', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 4),
            Text(auth.email, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 28),
            _ProfileMenuItem(icon: Icons.settings_outlined, label: 'Settings', onTap: () => Navigator.pushNamed(context, AppRoutes.settings)),
            _ProfileMenuItem(icon: Icons.info_outline_rounded, label: 'About', onTap: () => Navigator.pushNamed(context, AppRoutes.about)),
            _ProfileMenuItem(icon: Icons.logout_rounded, label: 'Logout', color: AppColors.accent, onTap: () {
              auth.logout();
              Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).bottomNavigationBarTheme.backgroundColor,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 20, offset: const Offset(0, -4))],
        borderRadius: const BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
        child: BottomNavigationBar(
          currentIndex: _navIndex,
          onTap: (i) => setState(() => _navIndex = i),
          elevation: 0,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home_rounded), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.checklist_outlined), activeIcon: Icon(Icons.checklist_rounded), label: 'Tasks'),
            BottomNavigationBarItem(icon: Icon(Icons.calendar_month_outlined), activeIcon: Icon(Icons.calendar_month_rounded), label: 'Calendar'),
            BottomNavigationBarItem(icon: Icon(Icons.person_outline_rounded), activeIcon: Icon(Icons.person_rounded), label: 'Profile'),
          ],
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning,';
    if (hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }
}

class _StatChip extends StatelessWidget {
  final String label, value;
  final Color color;
  final IconData icon;

  const _StatChip({required this.label, required this.value, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 20, color: color)),
            Text(label, style: const TextStyle(fontFamily: 'Nunito', fontSize: 11, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const _ProfileMenuItem({required this.icon, required this.label, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.textPrimary;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: ListTile(
        leading: Container(
          width: 40, height: 40,
          decoration: BoxDecoration(color: c.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: c, size: 20),
        ),
        title: Text(label, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w600, color: c)),
        trailing: Icon(Icons.chevron_right_rounded, color: AppColors.textDisabled),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
