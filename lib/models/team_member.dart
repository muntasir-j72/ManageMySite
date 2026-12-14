import 'user.dart';

class TeamMember {
  final String id;
  final String name;
  final UserRole role;
  final String projectId;

  const TeamMember({
    required this.id,
    required this.name,
    required this.role,
    required this.projectId,
  });
}