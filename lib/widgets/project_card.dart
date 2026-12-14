import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../models/project.dart';

class ProjectCard extends StatelessWidget {
  final Project project;
  final VoidCallback onTap;

  const ProjectCard({
    super.key,
    required this.project,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: MMSColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: MMSColors.border,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTopRow(),
                const SizedBox(height: 14),
                _buildLocation(),
                if (project.description.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _buildDescription(),
                ],
                const SizedBox(height: 16),
                _buildOpenAction(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: MMSColors.ice.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: const Icon(
            Icons.business_outlined,
            color: MMSColors.navy,
            size: 23,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            project.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: MMSColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: MMSColors.background,
            borderRadius: BorderRadius.circular(9),
          ),
          alignment: Alignment.center,
          child: const Icon(
            Icons.arrow_forward_ios,
            size: 13,
            color: MMSColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildLocation() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.location_on_outlined,
          size: 18,
          color: MMSColors.navy,
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            project.location,
            style: const TextStyle(
              color: MMSColors.textSecondary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDescription() {
    return Text(
      project.description,
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        color: MMSColors.textSecondary,
        fontSize: 13,
        height: 1.45,
      ),
    );
  }

  Widget _buildOpenAction() {
    return Column(
      children: [
        const Divider(
          height: 1,
          color: MMSColors.border,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: MMSColors.ice.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.open_in_new,
                size: 15,
                color: MMSColors.navy,
              ),
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Open project workspace',
                style: TextStyle(
                  color: MMSColors.navy,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right,
              size: 20,
              color: MMSColors.textSecondary,
            ),
          ],
        ),
      ],
    );
  }
}