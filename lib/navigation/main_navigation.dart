import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../providers/cloud_sync_provider.dart';
import '../providers/recurring_provider.dart';
import '../providers/transaction_provider.dart';
import '../screens/debt/debt_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/reports/reports_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/transactions/add_transaction_screen.dart';
import '../screens/transactions/recurring_transactions_screen.dart';
import '../screens/transactions/transactions_screen.dart';
import '../services/notification_service.dart';
import '../widgets/app_backdrop.dart';
import '../widgets/floating_nav_dock.dart';
import '../widgets/savings_transfer_sheet.dart';
import '../widgets/scallop_badge.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation>
    with WidgetsBindingObserver {
  int _currentIndex = 0;
  late final PageController _pageController = PageController();
  bool _isAnimatingToPage = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      context
          .read<CloudSyncProvider>()
          .scheduleAutoSync(delay: const Duration(seconds: 3));

      NotificationService.checkDailyReminder(context);

      final recurring = context.read<RecurringProvider>();
      await recurring.load();
      if (!mounted) return;
      final due = recurring.dueItems;
      if (due.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            content: Row(
              children: [
                const Icon(Icons.autorenew_rounded, color: Colors.cyanAccent),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${due.length} recurring ${due.length == 1 ? 'item is' : 'items are'} due this month.',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            action: SnackBarAction(
              label: 'Review',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const RecurringTransactionsScreen(),
                  ),
                );
              },
            ),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context
          .read<CloudSyncProvider>()
          .scheduleAutoSync(delay: const Duration(seconds: 2));
      NotificationService.checkDailyReminder(context);
    }
  }

  final _screens = const [
    _KeepAlivePage(child: HomeScreen()),
    _KeepAlivePage(child: TransactionsScreen()),
    _KeepAlivePage(child: ReportsScreen()),
    _KeepAlivePage(child: SettingsScreen()),
  ];

  Future<void> _selectTab(int index) async {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
    _isAnimatingToPage = true;
    try {
      await _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    } finally {
      _isAnimatingToPage = false;
    }
  }

  Future<void> _quickAdd() async {
    await HapticFeedback.selectionClick();
    if (!mounted) return;

    final action = await showModalBottomSheet<_QuickAction>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Quick Add',
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),
              const SizedBox(height: 14),
              _QuickTile(
                icon: Icons.south_west_rounded,
                title: 'Cash In',
                color: AppSemanticColors.income(sheetContext),
                onTap: () => Navigator.pop(sheetContext, _QuickAction.cashIn),
              ),
              _QuickTile(
                icon: Icons.north_east_rounded,
                title: 'Cash Out',
                color: AppSemanticColors.expense(sheetContext),
                onTap: () => Navigator.pop(sheetContext, _QuickAction.cashOut),
              ),
              _QuickTile(
                icon: Icons.savings_outlined,
                title: 'Add to Savings',
                color: AppSemanticColors.savings(sheetContext),
                onTap: () => Navigator.pop(sheetContext, _QuickAction.savings),
              ),
              _QuickTile(
                icon: Icons.handshake_outlined,
                title: 'Add Debt',
                color: Theme.of(sheetContext).colorScheme.primary,
                onTap: () => Navigator.pop(sheetContext, _QuickAction.debt),
              ),
            ],
          ),
        ),
      ),
    );

    if (!mounted || action == null) return;

    if (action == _QuickAction.debt) {
      await Navigator.push<void>(
        context,
        MaterialPageRoute(
          builder: (_) => const DebtScreen(openAddOnStart: true),
        ),
      );
      return;
    }

    if (action == _QuickAction.savings) {
      final changed = await showSavingsTransferSheet(
        context,
        deposit: true,
      );

      if (!mounted || changed != true) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Money moved to savings.')));
      return;
    }

    final type = action == _QuickAction.cashIn ? 'income' : 'expense';
    final transactions = context.read<TransactionProvider>();
    final initialDate = transactions.isCurrentMonthSelected
        ? DateTime.now()
        : DateTime(
            transactions.selectedMonth.year,
            transactions.selectedMonth.month,
            1,
            12,
            0,
          );

    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddTransactionScreen(
          initialType: type,
          initialDate: initialDate,
        ),
      ),
    );

    if (!mounted || saved != true) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(type == 'income' ? 'Cash in saved.' : 'Cash out saved.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop || _currentIndex == 0) return;
        HapticFeedback.selectionClick();
        _selectTab(0);
      },
      child: Scaffold(
        extendBody: true,
        body: AppBackdropBackground(
          child: SafeArea(
            top: false,
            child: PageView(
              controller: _pageController,
              physics: const PageScrollPhysics(),
              onPageChanged: (index) {
                if (_isAnimatingToPage || index == _currentIndex) return;
                HapticFeedback.selectionClick();
                setState(() => _currentIndex = index);
              },
              children: _screens,
            ),
          ),
        ),
        floatingActionButton: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          switchInCurve: Curves.easeOutBack,
          switchOutCurve: Curves.easeIn,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(scale: animation, child: child),
          ),
          child: _currentIndex == 0
              ? FloatingActionButton.extended(
                  key: const ValueKey('home-add-fab'),
                  onPressed: _quickAdd,
                  tooltip: 'Quick Add',
                  shape: const StadiumBorder(),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text(
                    'Add',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                )
              : const SizedBox.shrink(key: ValueKey('no-fab')),
        ),
        bottomNavigationBar: FloatingNavDock(
          selectedIndex: _currentIndex,
          onSelected: _selectTab,
          items: const [
            FloatingNavDockItem(
              icon: Icons.home_outlined,
              selectedIcon: Icons.home_rounded,
              label: 'Home',
            ),
            FloatingNavDockItem(
              icon: Icons.receipt_long_outlined,
              selectedIcon: Icons.receipt_long_rounded,
              label: 'Transactions',
            ),
            FloatingNavDockItem(
              icon: Icons.insights_outlined,
              selectedIcon: Icons.insights_rounded,
              label: 'Reports',
            ),
            FloatingNavDockItem(
              icon: Icons.settings_outlined,
              selectedIcon: Icons.settings_rounded,
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}

class _KeepAlivePage extends StatefulWidget {
  final Widget child;

  const _KeepAlivePage({required this.child});

  @override
  State<_KeepAlivePage> createState() => _KeepAlivePageState();
}

class _KeepAlivePageState extends State<_KeepAlivePage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

enum _QuickAction { cashIn, cashOut, savings, debt }

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  const _QuickTile({
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: ScallopBadge(icon: icon, color: color, size: 44, iconSize: 20),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      trailing: const Icon(Icons.chevron_right_rounded),
    );
  }
}
