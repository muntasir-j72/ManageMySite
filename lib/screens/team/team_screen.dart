import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../data/mock_data.dart';

import '../../models/team_member.dart';
import '../../models/user.dart';
import '../../state/app_state.dart';

class TeamScreen extends StatelessWidget {
  const TeamScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final role = appState.selectedRole;
    final selectedProject = appState.selectedProject;

    final members = _membersForRole(
      appState,
      role,
      selectedProject?.id,
    );

    final canManageTeam = role == UserRole.builder;

    return Scaffold(
      backgroundColor: MMSColors.background,
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
          children: [
            _buildHeader(context, role),
            const SizedBox(height: 20),
            _buildSummary(members, canManageTeam),
            const SizedBox(height: 24),
            _buildTeamSection(
              context,
              members,
              canManageTeam,
            ),
          ],
        ),
      ),
      floatingActionButton: canManageTeam
          ? FloatingActionButton.extended(
        onPressed: () => _showInviteMemberDialog(context),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Invite Member'),
      )
          : null,
    );
  }

  Widget _buildHeader(
      BuildContext context,
      UserRole? role,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Team',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: MMSColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _subtitleForRole(role),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: MMSColors.textSecondary,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  String _subtitleForRole(UserRole? role) {
    switch (role) {
      case UserRole.builder:
        return 'Manage project team members and their roles.';
      case UserRole.projectManager:
        return 'View the team members assigned to your projects.';
      case UserRole.engineer:
        return 'View team members involved in your projects.';
      case UserRole.contractor:
        return 'View the project team.';
      case UserRole.viewer:
        return 'View project team information.';
      case null:
        return 'View project team information.';
    }
  }

  Widget _buildSummary(
      List<TeamMember> members,
      bool canManageTeam,
      ) {
    final roleCount = members.map((member) => member.role).toSet().length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: MMSColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: MMSColors.border,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: MMSColors.ice.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.groups_outlined,
              color: MMSColors.navy,
              size: 25,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Team members',
                  style: TextStyle(
                    color: MMSColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  members.length.toString(),
                  style: const TextStyle(
                    color: MMSColors.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          if (canManageTeam)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  'Roles',
                  style: TextStyle(
                    color: MMSColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  roleCount.toString(),
                  style: const TextStyle(
                    color: MMSColors.navy,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildTeamSection(
      BuildContext context,
      List<TeamMember> members,
      bool canManageTeam,
      ) {
    if (members.isEmpty) {
      return _buildEmptyState();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Team Members',
          style: TextStyle(
            color: MMSColors.textPrimary,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        ...members.map(
              (member) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _TeamMemberCard(
              member: member,
              canManageTeam: canManageTeam,
              onView: () => _showMemberDetails(
                context,
                member,
              ),
              onEditRole: canManageTeam
                  ? () => _showEditRoleDialog(
                context,
                member,
              )
                  : null,
              onRemove: canManageTeam
                  ? () => _showRemoveConfirmation(
                context,
                member,
              )
                  : null,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
      decoration: BoxDecoration(
        color: MMSColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: MMSColors.border,
        ),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.groups_outlined,
            size: 42,
            color: MMSColors.textSecondary,
          ),
          SizedBox(height: 12),
          Text(
            'No team members',
            style: TextStyle(
              color: MMSColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'There are no team members currently assigned to this project.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: MMSColors.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  List<TeamMember> _membersForRole(
      AppState appState,
      UserRole? role,
      String? selectedProjectId,
      ) {
    if (role == null) {
      return const [];
    }

    Iterable<TeamMember> members = appState.teamMembers;

    if (selectedProjectId != null) {
      members = members.where(
            (member) => member.projectId == selectedProjectId,
      );
    } else {
      final projectIds = members
          .where((member) => member.role == role)
          .map((member) => member.projectId)
          .toSet();

      members = members.where(
            (member) => projectIds.contains(member.projectId),
      );
    }

    return members.toList();
  }

  void _showMemberDetails(
      BuildContext context,
      TeamMember member,
      ) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: MMSColors.surface,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _MemberAvatar(
                      name: member.name,
                      large: true,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            member.name,
                            style: const TextStyle(
                              color: MMSColors.textPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _roleLabel(member.role),
                            style: const TextStyle(
                              color: MMSColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _DetailRow(
                  icon: Icons.badge_outlined,
                  label: 'Role',
                  value: _roleLabel(member.role),
                ),
                const SizedBox(height: 12),
                _DetailRow(
                  icon: Icons.business_outlined,
                  label: 'Project',
                  value: _projectName(member.projectId),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showInviteMemberDialog(
      BuildContext context,
      ) async {
    final appState = context.read<AppState>();
    final nameController = TextEditingController();

    UserRole selectedRole = UserRole.engineer;
    String? selectedProjectId = appState.selectedProject?.id;

    if (selectedProjectId == null && MockData.projects.isNotEmpty) {
      selectedProjectId = MockData.projects.first.id;
    }

    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Invite Member'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: nameController,
                        autofocus: true,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Member name',
                          hintText: 'Enter member name',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Enter a member name';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<UserRole>(
                        initialValue: selectedRole,
                        decoration: const InputDecoration(
                          labelText: 'Role',
                        ),
                        items: UserRole.values
                            .map(
                              (role) => DropdownMenuItem<UserRole>(
                            value: role,
                            child: Text(_roleLabel(role)),
                          ),
                        )
                            .toList(),
                        onChanged: (value) {
                          if (value == null) return;

                          setState(() {
                            selectedRole = value;
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        initialValue: selectedProjectId,
                        decoration: const InputDecoration(
                          labelText: 'Project',
                        ),
                        items: MockData.projects
                            .map(
                              (project) => DropdownMenuItem<String>(
                            value: project.id,
                            child: Text(project.name),
                          ),
                        )
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedProjectId = value;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    if (!formKey.currentState!.validate()) {
                      return;
                    }

                    final projectId = selectedProjectId;

                    if (projectId == null) {
                      return;
                    }

                    appState.addTeamMember(
                      name: nameController.text.trim(),
                      role: selectedRole,
                      projectId: projectId,
                    );

                    Navigator.pop(dialogContext);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${nameController.text.trim()} added to the team.',
                        ),
                      ),
                    );
                  },
                  child: const Text('Add Member'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
  }

  Future<void> _showEditRoleDialog(
      BuildContext context,
      TeamMember member,
      ) async {
    final appState = context.read<AppState>();
    UserRole selectedRole = member.role;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Edit Role'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member.name,
                    style: const TextStyle(
                      color: MMSColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<UserRole>(
                    initialValue: selectedRole,
                    decoration: const InputDecoration(
                      labelText: 'Role',
                    ),
                    items: UserRole.values
                        .map(
                          (role) => DropdownMenuItem<UserRole>(
                        value: role,
                        child: Text(_roleLabel(role)),
                      ),
                    )
                        .toList(),
                    onChanged: (value) {
                      if (value == null) return;

                      setState(() {
                        selectedRole = value;
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    appState.updateTeamMemberRole(
                      memberId: member.id,
                      role: selectedRole,
                    );

                    Navigator.pop(dialogContext);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${member.name} is now a ${_roleLabel(selectedRole)}.',
                        ),
                      ),
                    );
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showRemoveConfirmation(
      BuildContext context,
      TeamMember member,
      ) async {
    final appState = context.read<AppState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Remove Member?'),
          content: Text(
            'Remove ${member.name} from the project team?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: MMSColors.danger,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    appState.removeTeamMember(member.id);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${member.name} was removed from the team.',
        ),
      ),
    );
  }

  String _projectName(String projectId) {
    for (final project in MockData.projects) {
      if (project.id == projectId) {
        return project.name;
      }
    }

    return 'Unknown project';
  }

  static String _roleLabel(UserRole role) {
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

class _TeamMemberCard extends StatelessWidget {
  final TeamMember member;
  final bool canManageTeam;
  final VoidCallback onView;
  final VoidCallback? onEditRole;
  final VoidCallback? onRemove;

  const _TeamMemberCard({
    required this.member,
    required this.canManageTeam,
    required this.onView,
    required this.onEditRole,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: MMSColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(
          color: MMSColors.border,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            _MemberAvatar(
              name: member.name,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: MMSColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    TeamScreen._roleLabel(member.role),
                    style: const TextStyle(
                      color: MMSColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            PopupMenuButton<String>(
              tooltip: 'Team member actions',
              onSelected: (value) {
                switch (value) {
                  case 'view':
                    onView();
                    break;
                  case 'edit':
                    onEditRole?.call();
                    break;
                  case 'remove':
                    onRemove?.call();
                    break;
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem<String>(
                  value: 'view',
                  child: Text('View member'),
                ),
                if (canManageTeam)
                  const PopupMenuItem<String>(
                    value: 'edit',
                    child: Text('Edit role'),
                  ),
                if (canManageTeam)
                  const PopupMenuItem<String>(
                    value: 'remove',
                    child: Text(
                      'Remove member',
                      style: TextStyle(
                        color: MMSColors.danger,
                      ),
                    ),
                  ),
              ],
              child: const Padding(
                padding: EdgeInsets.all(8),
                child: Icon(
                  Icons.more_vert,
                  color: MMSColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MemberAvatar extends StatelessWidget {
  final String name;
  final bool large;

  const _MemberAvatar({
    required this.name,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) {
    final size = large ? 52.0 : 44.0;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: MMSColors.ice.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(large ? 14 : 12),
      ),
      alignment: Alignment.center,
      child: Text(
        _initials(name),
        style: TextStyle(
          color: MMSColors.navy,
          fontSize: large ? 16 : 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  String _initials(String value) {
    final parts = value.trim().split(RegExp(r'\s+'));

    if (parts.isEmpty || parts.first.isEmpty) {
      return '?';
    }

    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }

    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
        .toUpperCase();
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 19,
          color: MMSColors.textSecondary,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: MMSColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  color: MMSColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}