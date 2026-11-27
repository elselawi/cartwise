import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/breakpoints.dart';
import '../core/haptics.dart';
import '../core/providers.dart';
import '../core/theme.dart';
import '../l10n/app_localizations.dart';
import '../widgets/brand_widgets.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.state, required this.child});
  final GoRouterState state;
  final Widget child;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with WidgetsBindingObserver {
  String? _runningHouseId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _startSync());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final engine = ref.read(syncEngineProvider);
      if (engine.houseId != null) unawaited(engine.syncNow());
    }
  }

  void _startSync() {
    final houseId = _houseIdFromLocation();
    if (houseId == null) return;
    unawaited(ref.read(syncEngineProvider).start(houseId));
    unawaited(ref.read(activeHouseIdProvider.notifier).select(houseId));
  }

  String? _houseIdFromLocation() {
    final parts = widget.state.uri.path.split('/');
    if (parts.length > 2 && parts[1] == 'house') return parts[2];
    return null;
  }

  int get _selected {
    final path = widget.state.uri.path;
    if (path.contains('/shopping')) return 1;
    if (path.contains('/meals')) return 2;
    if (path.contains('/insights')) return 3;
    if (path.contains('/settings')) return 4;
    return 0;
  }

  void _go(int index) {
    final houseId = _houseIdFromLocation();
    if (houseId == null) return;
    AppHaptics.select();
    switch (index) {
      case 0:
        context.go('/house/$houseId/lists');
      case 1:
        context.go('/house/$houseId/shopping');
      case 2:
        context.go('/house/$houseId/meals');
      case 3:
        context.go('/house/$houseId/insights');
      case 4:
        context.go('/house/$houseId/settings');
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeHouse = ref.watch(activeHouseIdProvider).value;
    final session = ref.watch(sessionControllerProvider).value;
    if (activeHouse != null && activeHouse != _runningHouseId) {
      _runningHouseId = activeHouse;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(ref.read(syncEngineProvider).start(activeHouse));
      });
    }
    if (session == null || (session.user == null && _runningHouseId != null)) {
      _runningHouseId = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(ref.read(syncEngineProvider).stop());
      });
    }
    final compact = isCompact(context);
    final wide = MediaQuery.sizeOf(context).width >= 1080;
    final l10n = AppLocalizations.of(context);

    final destinations = [
      _NavDestination(
        icon: Icons.grid_view_rounded,
        selectedIcon: Icons.grid_view_rounded,
        label: l10n.navList,
        tint: AppColors.pine,
      ),
      _NavDestination(
        icon: Icons.shopping_basket_outlined,
        selectedIcon: Icons.shopping_basket,
        label: l10n.navShop,
        tint: AppColors.coral,
      ),
      _NavDestination(
        icon: Icons.restaurant_outlined,
        selectedIcon: Icons.restaurant,
        label: l10n.meals,
        tint: const Color(0xFFD18B24),
      ),
      _NavDestination(
        icon: Icons.insights_outlined,
        selectedIcon: Icons.insights,
        label: l10n.history,
        tint: const Color(0xFF4B7B9C),
      ),
      _NavDestination(
        icon: Icons.cottage_outlined,
        selectedIcon: Icons.cottage,
        label: l10n.house,
        tint: AppColors.moss,
      ),
    ];

    if (compact) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: AppBackdrop(
          dark: Theme.of(context).brightness == Brightness.dark,
          child: widget.child,
        ),
        bottomNavigationBar: _FloatingNavBar(
          selected: _selected,
          destinations: destinations,
          onDestinationSelected: _go,
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackdrop(
        dark: Theme.of(context).brightness == Brightness.dark,
        child: Row(
          children: [
            _SideRail(
              wide: wide,
              selected: _selected,
              destinations: destinations,
              onDestinationSelected: _go,
              userName: session?.user?.displayName,
              userColor: _userColor(session?.user?.color),
            ),
            Expanded(child: widget.child),
          ],
        ),
      ),
    );
  }

  Color _userColor(String? value) {
    if (value == null || value.isEmpty) return AppColors.coral;
    try {
      return Color(int.parse(value.replaceFirst('#', '0xFF')));
    } catch (_) {
      return AppColors.coral;
    }
  }
}

class _NavDestination {
  const _NavDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.tint,
  });
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final Color tint;
}

class _FloatingNavBar extends StatelessWidget {
  const _FloatingNavBar({
    required this.selected,
    required this.destinations,
    required this.onDestinationSelected,
  });
  final int selected;
  final List<_NavDestination> destinations;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            decoration: BoxDecoration(
              color: (dark ? AppColors.nightRaised : Colors.white).withValues(
                alpha: 0.88,
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.55),
              ),
              boxShadow: AppShadows.soft(Theme.of(context).brightness),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            child: NavigationBar(
              selectedIndex: selected,
              onDestinationSelected: onDestinationSelected,
              backgroundColor: Colors.transparent,
              height: 62,
              elevation: 0,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              destinations: [
                for (final d in destinations)
                  NavigationDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selectedIcon),
                    label: d.label,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SideRail extends StatelessWidget {
  const _SideRail({
    required this.wide,
    required this.selected,
    required this.destinations,
    required this.onDestinationSelected,
    this.userName,
    this.userColor,
  });
  final bool wide;
  final int selected;
  final List<_NavDestination> destinations;
  final ValueChanged<int> onDestinationSelected;
  final String? userName;
  final Color? userColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final initial = (userName?.trim().isNotEmpty ?? false)
        ? userName!.trim().characters.first.toUpperCase()
        : 'C';
    return Container(
      width: wide ? 236 : 92,
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: 0.55),
        border: BorderDirectional(
          end: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.45)),
        ),
      ),
      child: SafeArea(
        right: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 18, 12, 16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: wide
                    ? MainAxisAlignment.start
                    : MainAxisAlignment.center,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      gradient: AppGradients.hero,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: AppShadows.glow(AppColors.forest),
                    ),
                    child: const Icon(
                      Icons.shopping_bag_rounded,
                      color: AppColors.lime,
                      size: 24,
                    ),
                  ),
                  if (wide) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'cartwise',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w900),
                          ),
                          Text(
                            AppLocalizations.of(context).tagline,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  letterSpacing: 0.2,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 28),
              Expanded(
                child: ListView.builder(
                  itemCount: destinations.length,
                  itemBuilder: (context, index) {
                    final d = destinations[index];
                    final active = selected == index;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () => onDestinationSelected(index),
                          child: AnimatedContainer(
                            duration: AppMotion.base,
                            curve: AppMotion.gentle,
                            padding: EdgeInsets.symmetric(
                              horizontal: wide ? 14 : 0,
                              vertical: 13,
                            ),
                            decoration: BoxDecoration(
                              color: active
                                  ? scheme.primaryContainer
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(18),
                              border: active
                                  ? Border.all(
                                      color: scheme.primary.withValues(
                                        alpha: 0.16,
                                      ),
                                    )
                                  : null,
                            ),
                            child: Row(
                              mainAxisAlignment: wide
                                  ? MainAxisAlignment.start
                                  : MainAxisAlignment.center,
                              children: [
                                AnimatedScale(
                                  scale: active ? 1.06 : 1,
                                  duration: AppMotion.fast,
                                  child: Icon(
                                    active ? d.selectedIcon : d.icon,
                                    size: 23,
                                    color: active
                                        ? scheme.primary
                                        : scheme.onSurfaceVariant,
                                  ),
                                ),
                                if (wide) ...[
                                  const SizedBox(width: 13),
                                  Expanded(
                                    child: Text(
                                      d.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelLarge
                                          ?.copyWith(
                                            color: active
                                                ? scheme.primary
                                                : scheme.onSurfaceVariant,
                                            fontWeight: active
                                                ? FontWeight.w800
                                                : FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                  if (active)
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: BoxDecoration(
                                        color: d.tint,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Tooltip(
                message: userName ?? AppLocalizations.of(context).profile,
                child: CircleAvatar(
                  radius: wide ? 22 : 20,
                  backgroundColor: userColor ?? AppColors.coral,
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
