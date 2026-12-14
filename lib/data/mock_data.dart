import '../models/project.dart';
import '../models/report.dart';
import '../models/team_member.dart';
import '../models/user.dart';

class MockData {
  // Demo users representing the five ManageMySite roles.
  static const List<User> users = [
    User(
      id: 'u1',
      name: 'John Builder',
      email: 'john@site.com',
      role: UserRole.builder,
    ),
    User(
      id: 'u2',
      name: 'Alice Engineer',
      email: 'alice@site.com',
      role: UserRole.engineer,
    ),
    User(
      id: 'u3',
      name: 'Charlie Contractor',
      email: 'charlie@site.com',
      role: UserRole.contractor,
    ),
    User(
      id: 'u4',
      name: 'Bob Manager',
      email: 'bob@site.com',
      role: UserRole.projectManager,
    ),
    User(
      id: 'u5',
      name: 'David Viewer',
      email: 'david@site.com',
      role: UserRole.viewer,
    ),
  ];

  // Demo projects used throughout the mobile application.
  static const List<Project> projects = [
    Project(
      id: 'p1',
      name: 'Downtown Apartments',
      location: 'New York, NY',
      description: 'Main residential complex construction.',
    ),
    Project(
      id: 'p2',
      name: 'Bridge Renovation',
      location: 'Seattle, WA',
      description: 'Structural reinforcement and painting.',
    ),
  ];

  // Demo team memberships connecting users to projects.
  static const List<TeamMember> teamMembers = [
    TeamMember(
      id: 'tm1',
      name: 'John Builder',
      role: UserRole.builder,
      projectId: 'p1',
    ),
    TeamMember(
      id: 'tm2',
      name: 'Alice Engineer',
      role: UserRole.engineer,
      projectId: 'p1',
    ),
    TeamMember(
      id: 'tm3',
      name: 'Charlie Contractor',
      role: UserRole.contractor,
      projectId: 'p2',
    ),
    TeamMember(
      id: 'tm4',
      name: 'Bob Manager',
      role: UserRole.projectManager,
      projectId: 'p1',
    ),
    TeamMember(
      id: 'tm5',
      name: 'David Viewer',
      role: UserRole.viewer,
      projectId: 'p1',
    ),
  ];

  // Demo reports used throughout the report workflow.
  static final List<Report> reports = [
    Report(
      id: 'r1',
      projectId: 'p1',
      title: 'Foundation Inspection',
      content: 'Concrete pour completed successfully.',
      status: ReportStatus.approved,
      authorId: 'u2',
      createdAt: DateTime(2023, 10, 1),
      location: 'Building A - Foundation',
      description:
      'Foundation concrete pour was completed and inspected. '
          'The completed work is ready for the next construction stage.',
      submittedBy: 'Alice Engineer',
      submittedAt: DateTime(2023, 10, 1, 10, 30),
      photos: [
        ReportPhoto(
          id: 'r1-photo-1',
          url: 'https://picsum.photos/seed/foundation-1/900/600',
          label: 'Foundation concrete work',
        ),
        ReportPhoto(
          id: 'r1-photo-2',
          url: 'https://picsum.photos/seed/foundation-2/900/600',
          label: 'Completed foundation section',
        ),
      ],
    ),

    Report(
      id: 'r2',
      projectId: 'p1',
      title: 'Safety Audit',
      content: 'Pending PPE verification.',
      status: ReportStatus.engineerReview,
      authorId: 'u1',
      createdAt: DateTime(2023, 10, 5),
      location: 'Building A - Main Site',
      description:
      'Safety inspection submitted for review. PPE compliance '
          'and site safety conditions require engineer verification.',
      submittedBy: 'John Builder',
      submittedAt: DateTime(2023, 10, 5, 9, 15),
      photos: [
        ReportPhoto(
          id: 'r2-photo-1',
          url: 'https://picsum.photos/seed/safety-1/900/600',
          label: 'Site safety inspection',
        ),
        ReportPhoto(
          id: 'r2-photo-2',
          url: 'https://picsum.photos/seed/safety-2/900/600',
          label: 'PPE verification area',
        ),
      ],
    ),

    Report(
      id: 'r3',
      projectId: 'p1',
      title: 'Electrical Installation',
      content: 'Electrical first-fix installation completed.',
      status: ReportStatus.builderReview,
      authorId: 'u3',
      createdAt: DateTime(2023, 10, 7),
      location: 'Building A - Level 2',
      description:
      'Electrical first-fix installation has been completed across '
          'the second floor and is ready for builder review.',
      submittedBy: 'Charlie Contractor',
      submittedAt: DateTime(2023, 10, 7, 14, 20),
      photos: [
        ReportPhoto(
          id: 'r3-photo-1',
          url: 'https://picsum.photos/seed/electrical-1/900/600',
          label: 'Electrical installation',
        ),
        ReportPhoto(
          id: 'r3-photo-2',
          url: 'https://picsum.photos/seed/electrical-2/900/600',
          label: 'Cable routing',
        ),
        ReportPhoto(
          id: 'r3-photo-3',
          url: 'https://picsum.photos/seed/electrical-3/900/600',
          label: 'Distribution point',
        ),
      ],
    ),

    Report(
      id: 'r4',
      projectId: 'p1',
      title: 'Brickwork Progress',
      content: 'External brickwork completed through level three.',
      status: ReportStatus.readyToPublish,
      authorId: 'u2',
      createdAt: DateTime(2023, 10, 10),
      location: 'Building A - External Walls',
      description:
      'External brickwork has progressed through level three. '
          'Engineer review is complete and the report is ready for publishing.',
      submittedBy: 'Alice Engineer',
      submittedAt: DateTime(2023, 10, 10, 11, 45),
      photos: [
        ReportPhoto(
          id: 'r4-photo-1',
          url: 'https://picsum.photos/seed/brickwork-1/900/600',
          label: 'External brickwork',
        ),
        ReportPhoto(
          id: 'r4-photo-2',
          url: 'https://picsum.photos/seed/brickwork-2/900/600',
          label: 'Level three progress',
        ),
      ],
    ),

    Report(
      id: 'r5',
      projectId: 'p1',
      title: 'Roofing Progress',
      content: 'Roof structure and waterproofing completed.',
      status: ReportStatus.published,
      authorId: 'u2',
      createdAt: DateTime(2023, 10, 12),
      location: 'Building A - Roof',
      description:
      'Roof structure has been completed and waterproofing works '
          'have passed inspection. This update has been published.',
      submittedBy: 'Alice Engineer',
      submittedAt: DateTime(2023, 10, 12, 15, 10),
      photos: [
        ReportPhoto(
          id: 'r5-photo-1',
          url: 'https://picsum.photos/seed/roof-1/900/600',
          label: 'Completed roof structure',
        ),
        ReportPhoto(
          id: 'r5-photo-2',
          url: 'https://picsum.photos/seed/roof-2/900/600',
          label: 'Waterproofing work',
        ),
      ],
      publishedAt: DateTime(2023, 10, 13, 9, 0),
    ),

    Report(
      id: 'r6',
      projectId: 'p1',
      title: 'Plumbing Installation',
      content: 'Plumbing installation requires corrections.',
      status: ReportStatus.contractorRevision,
      authorId: 'u3',
      createdAt: DateTime(2023, 10, 14),
      location: 'Building A - Level 1',
      description:
      'Plumbing installation was inspected and several items '
          'require correction before approval.',
      submittedBy: 'Charlie Contractor',
      submittedAt: DateTime(2023, 10, 14, 13, 40),
      photos: [
        ReportPhoto(
          id: 'r6-photo-1',
          url: 'https://picsum.photos/seed/plumbing-1/900/600',
          label: 'Plumbing installation',
        ),
      ],
      feedback:
      'Please correct the identified pipe supports and resubmit '
          'the report with updated site evidence.',
      declineReason:
      'Pipe supports require correction before approval.',
    ),

    Report(
      id: 'r7',
      projectId: 'p1',
      title: 'Interior Framing',
      content: 'Interior framing update withdrawn from public access.',
      status: ReportStatus.withdrawn,
      authorId: 'u2',
      createdAt: DateTime(2023, 10, 16),
      location: 'Building A - Level 3',
      description:
      'Interior framing was previously published but has been '
          'withdrawn pending updated construction information.',
      submittedBy: 'Alice Engineer',
      submittedAt: DateTime(2023, 10, 16, 10, 0),
      photos: [
        ReportPhoto(
          id: 'r7-photo-1',
          url: 'https://picsum.photos/seed/framing-1/900/600',
          label: 'Interior framing',
        ),
      ],
      publishedAt: DateTime(2023, 10, 17, 9, 0),
      withdrawnBy: 'John Builder',
      withdrawalReason:
      'Update withdrawn while construction information is being revised.',
    ),
  ];
}