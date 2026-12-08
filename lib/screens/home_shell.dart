import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../game_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/effects.dart';
import '../widgets/motion.dart';
import '../widgets/system_widgets.dart';
import 'battle_screen.dart';
import 'life_screen.dart';
import 'menu_screen.dart';
import 'progress_screen.dart';
import 'today_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  int _index = 0;
  bool _showing = false;
  Timer? _dayTimer;
  late String _seenDay;
  late GameState _state;

  @override
  void initState() {
    super.initState();
    _state = context.read<GameState>();
    _seenDay = dateKey(today());
    WidgetsBinding.instance.addObserver(this);
    _state.addListener(_scheduleDrain);
    _dayTimer = Timer.periodic(const Duration(seconds: 30), (_) => _checkDayChange());
    WidgetsBinding.instance.addPostFrameCallback((_) => _drainEvents());
  }

  void _checkDayChange() {
    final k = dateKey(today());
    if (k != _seenDay) {
      _seenDay = k;
      _state.refreshDay();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) {
      _seenDay = dateKey(today());
      _state.refreshDay();
    }
  }

  void _scheduleDrain() {
    if (_state.events.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _drainEvents());
    WidgetsBinding.instance.scheduleFrame();
  }

  Future<void> _drainEvents() async {
    if (_showing || !mounted) return;
    final e = _state.takeEvent();
    if (e == null) return;
    _showing = true;
    await showSystemDialog(context, e);
    _showing = false;
    if (mounted) _drainEvents();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _state.removeListener(_scheduleDrain);
    _dayTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final menuBadge = g.chests.length + g.unreadLore + g.availableSkills + g.readyChallenges;
    final progressBadge = g.advices.length + (g.profile == null ? 1 : 0);
    final battleActive = g.focus != null;
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: SysBackground()),
          FadeIndexedStack(
            index: _index,
            children: const [
              TodayScreen(),
              LifeScreen(),
              ProgressScreen(),
              BattleScreen(),
              MenuScreen(),
            ],
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        height: 64,
        onDestinationSelected: (i) {
          haptic();
          setState(() => _index = i);
        },
        destinations: [
          const NavigationDestination(icon: Icon(Icons.checklist_rtl), label: 'Görevler'),
          const NavigationDestination(icon: Icon(Icons.hexagon_outlined), label: 'Hayat'),
          NavigationDestination(
            icon: Badge(
                isLabelVisible: progressBadge > 0, label: Text('$progressBadge'), child: const Icon(Icons.insights)),
            label: 'Gelişim',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: battleActive,
              backgroundColor: Sys.accent,
              smallSize: 8,
              child: const Icon(Icons.whatshot_outlined),
            ),
            label: 'Savaş',
          ),
          NavigationDestination(
            icon: Badge(isLabelVisible: menuBadge > 0, label: Text('$menuBadge'), child: const Icon(Icons.grid_view)),
            label: 'Menü',
          ),
        ],
      ),
    );
  }
}
