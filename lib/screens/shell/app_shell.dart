import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../data/navigation_data.dart';
import '../../models/user.dart';
import '../../state/app_state.dart';
import '../../widgets/manage_my_site_logo.dart';

class AppShell extends StatelessWidget {
  final UserRole role;
  final String currentRoute;
  final Widget child;

  const AppShell({
    super.key,
    required this.role,
    required this.currentRoute,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final destinations = NavigationData.getDestinationsForRole(role);
    final primaryDestinations = _primaryDestinations(destinations);

    final currentIndex = _currentIndex(primaryDestinations);

    return Scaffold(
      backgroundColor: MMSColors.background,
      appBar: _buildAppBar(context),
      body: SafeArea(
        top: false,
        child: child,
      ),
      bottomNavigationBar: _buildBottomNavigation(
        context,
        primaryDestinations,
        currentIndex,
      ),
    );
  }

  // ============================================================
  // APP BAR
  // ============================================================

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: MMSColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 1,
      titleSpacing: 16,
      title: Row(
        children: [
          const ManageMySiteLogo(size: 34),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'ManageMySite',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: MMSColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'Notifications',
          icon: const Icon(
            Icons.notifications_none_outlined,
            color: MMSColors.textPrimary,
          ),
          onPressed: () {
            Navigator.pushNamed(
              context,
              NavigationData.notifications,
            );
          },
        ),
        _buildAccountMenu(context),
        const SizedBox(width: 4),
      ],
    );
  }

  // ============================================================
  // ACCOUNT MENU
  // ============================================================

  Widget _buildAccountMenu(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'Account',
      icon: const Icon(
        Icons.account_circle_outlined,
        color: MMSColors.textPrimary,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      onSelected: (value) async {
        switch (value) {
          case 'settings':
            Navigator.pushNamed(
              context,
              NavigationData.settings,
            );
            break;

          case 'more':
            _showMoreNavigation(context);
            break;

          case 'change_role':
            await _changeRole(context);
            break;

          case 'logout':
            await _logout(context);
            break;
        }
      },
      itemBuilder: (context) {
        return [
          PopupMenuItem<String>(
            enabled: false,
            value: 'role',
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: MMSColors.ice.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.person_outline,
                    size: 19,
                    color: MMSColors.navy,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _roleName(role),
                    style: const TextStyle(
                      color: MMSColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const PopupMenuDivider(),
          const PopupMenuItem<String>(
            value: 'settings',
            child: Row(
              children: [
                Icon(Icons.settings_outlined),
                SizedBox(width: 10),
                Text('Settings'),
              ],
            ),
          ),
          const PopupMenuItem<String>(
            value: 'more',
            child: Row(
              children: [
                Icon(Icons.apps_outlined),
                SizedBox(width: 10),
                Text('More'),
              ],
            ),
          ),
          const PopupMenuItem<String>(
            value: 'change_role',
            child: Row(
              children: [
                Icon(Icons.switch_account_outlined),
                SizedBox(width: 10),
                Text('Change Role'),
              ],
            ),
          ),
          const PopupMenuDivider(),
          const PopupMenuItem<String>(
            value: 'logout',
            child: Row(
              children: [
                Icon(Icons.logout),
                SizedBox(width: 10),
                Text('Logout'),
              ],
            ),
          ),
        ];
      },
    );
  }

  Future<void> _changeRole(BuildContext context) async {
    await context.read<AppState>().changeRole();

    if (!context.mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/',
          (route) => false,
    );
  }

  Future<void> _logout(BuildContext context) async {
    await context.read<AppState>().logout();

    if (!context.mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/',
          (route) => false,
    );
  }

  // ============================================================
  // BOTTOM NAVIGATION
  // ============================================================

  Widget _buildBottomNavigation(
      BuildContext context,
      List<NavDestination> destinations,
      int currentIndex,
      ) {
    if (destinations.isEmpty) {
      return const SizedBox.shrink();
    }

    return SafeArea(
      top: false,
      child: NavigationBar(
        backgroundColor: MMSColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        selectedIndex: currentIndex,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        height: 68,
        destinations: destinations.map(
              (destination) {
            return NavigationDestination(
              icon: Icon(
                destination.icon,
                color: MMSColors.textSecondary,
              ),
              selectedIcon: Icon(
                destination.icon,
                color: MMSColors.navy,
              ),
              label: destination.label,
              tooltip: destination.label,
            );
          },
        ).toList(),
        onDestinationSelected: (index) {
          if (index < 0 || index >= destinations.length) {
            return;
          }

          final destination = destinations[index];

          if (destination.route == currentRoute) {
            return;
          }

          Navigator.pushReplacementNamed(
            context,
            destination.route,
          );
        },
      ),
    );
  }

  // ============================================================
  // PRIMARY MOBILE NAVIGATION
  // ============================================================

  List<NavDestination> _primaryDestinations(
      List<NavDestination> destinations,
      ) {
    const preferredRoutes = [
      NavigationData.dashboard,
      NavigationData.projects,
      NavigationData.planning,
      NavigationData.reports,
      NavigationData.queries,
    ];

    final selected = <NavDestination>[];

    // Keep the most useful/common destinations in a predictable
    // mobile order.
    for (final route in preferredRoutes) {
      for (final destination in destinations) {
        if (destination.route == route &&
            !selected.contains(destination)) {
          selected.add(destination);
          break;
        }
      }

      if (selected.length == 5) {
        break;
      }
    }

    // Fill remaining slots with role-specific destinations.
    //
    // Examples:
    // Builder   -> Builder Review
    // Engineer  -> Engineer Review
    // Contractor -> My Reports
    for (final destination in destinations) {
      if (selected.length == 5) {
        break;
      }

      if (selected.contains(destination)) {
        continue;
      }

      if (_isGlobalSecondaryDestination(destination.route)) {
        continue;
      }

      selected.add(destination);
    }

    return selected;
  }

  int _currentIndex(
      List<NavDestination> destinations,
      ) {
    final index = destinations.indexWhere(
          (destination) => destination.route == currentRoute,
    );

    return index < 0 ? 0 : index;
  }

  bool _isGlobalSecondaryDestination(String route) {
    return route == NavigationData.notifications ||
        route == NavigationData.audit ||
        route == NavigationData.settings;
  }

  // ============================================================
  // MORE NAVIGATION
  // ============================================================

  void _showMoreNavigation(BuildContext context) {
    final destinations =
    NavigationData.getDestinationsForRole(role);

    final primary = _primaryDestinations(destinations);

    final roleSpecific = destinations
        .where(
          (destination) => !primary.contains(destination),
    )
        .toList();

    final global = NavigationData.getSecondaryDestinations();

    final items = <NavDestination>[];

    for (final destination in [
      ...roleSpecific,
      ...global,
    ]) {
      if (!items.any(
            (item) => item.route == destination.route,
      )) {
        items.add(destination);
      }
    }

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: MMSColors.surface,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              16,
              4,
              16,
              20,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxHeight: 520,
              ),
              child: ListView(
                shrinkWrap: true,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(
                      4,
                      8,
                      4,
                      12,
                    ),
                    child: Text(
                      'More',
                      style: TextStyle(
                        color: MMSColors.textPrimary,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (items.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'No additional sections are available.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: MMSColors.textSecondary,
                        ),
                      ),
                    )
                  else
                    ...items.map(
                          (destination) {
                        return Padding(
                          padding: const EdgeInsets.only(
                            bottom: 4,
                          ),
                          child: ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius.circular(10),
                            ),
                            leading: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: MMSColors.ice.withValues(
                                  alpha: 0.5,
                                ),
                                borderRadius:
                                BorderRadius.circular(9),
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                destination.icon,
                                size: 20,
                                color: MMSColors.navy,
                              ),
                            ),
                            title: Text(
                              destination.label,
                              style: const TextStyle(
                                color: MMSColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.chevron_right,
                              color: MMSColors.textSecondary,
                            ),
                            onTap: () {
                              Navigator.pop(sheetContext);

                              if (destination.route ==
                                  currentRoute) {
                                return;
                              }

                              Navigator.pushNamed(
                                context,
                                destination.route,
                              );
                            },
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // ROLE NAME
  // ============================================================

  String _roleName(UserRole role) {
    switch (role) {
      case UserRole.builder:
        return 'Builder';

      case UserRole.engineer:
        return 'Engineer';

      case UserRole.contractor:
        return 'Contractor';

      case UserRole.projectManager:
        return 'Project Manager';

      case UserRole.viewer:
        return 'Viewer';
    }
  }
}