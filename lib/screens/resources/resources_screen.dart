import 'package:flutter/material.dart';

import '../../app/theme.dart';

class ResourcesScreen extends StatefulWidget {
  const ResourcesScreen({super.key});

  @override
  State<ResourcesScreen> createState() => _ResourcesScreenState();
}

class _ResourcesScreenState extends State<ResourcesScreen> {
  static const _resources = [
    _ResourceItem(
      name: 'Concrete mixer',
      category: 'Equipment',
      availability: 'Available',
      quantity: '2 units',
      icon: Icons.precision_manufacturing_outlined,
    ),
    _ResourceItem(
      name: 'Rebar steel',
      category: 'Materials',
      availability: 'Low stock',
      quantity: '180 kg',
      icon: Icons.construction_outlined,
    ),
    _ResourceItem(
      name: 'Site safety kit',
      category: 'Safety',
      availability: 'Available',
      quantity: '24 kits',
      icon: Icons.health_and_safety_outlined,
    ),
    _ResourceItem(
      name: 'Scaffolding set',
      category: 'Equipment',
      availability: 'In use',
      quantity: '6 sets',
      icon: Icons.foundation_outlined,
    ),
  ];

  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final categories = [
      'All',
      ..._resources.map((item) => item.category).toSet(),
    ];
    final visibleResources = _selectedCategory == 'All'
        ? _resources
        : _resources
              .where((item) => item.category == _selectedCategory)
              .toList();

    return Scaffold(
      backgroundColor: MMSColors.background,
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
          children: [
            Text(
              'Resources',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: MMSColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Track materials, equipment, and safety resources across your projects.',
              style: TextStyle(color: MMSColors.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 20),
            _buildSummary(),
            const SizedBox(height: 24),
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final category = categories[index];
                  return FilterChip(
                    label: Text(category),
                    selected: category == _selectedCategory,
                    onSelected: (_) {
                      setState(() => _selectedCategory = category);
                    },
                    selectedColor: MMSColors.ice,
                    checkmarkColor: MMSColors.navy,
                    side: const BorderSide(color: MMSColors.border),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            ...visibleResources.map(_buildResourceCard),
          ],
        ),
      ),
    );
  }

  Widget _buildSummary() {
    return Row(
      children: [
        Expanded(
          child: _summaryCard(Icons.inventory_2_outlined, '12', 'Total items'),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _summaryCard(Icons.check_circle_outline, '8', 'Available'),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _summaryCard(Icons.warning_amber_outlined, '2', 'Attention'),
        ),
      ],
    );
  }

  Widget _summaryCard(IconData icon, String value, String label) {
    return Container(
      constraints: const BoxConstraints(minHeight: 88),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: MMSColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: MMSColors.border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: MMSColors.navy),
          const SizedBox(height: 7),
          Text(
            value,
            style: const TextStyle(
              color: MMSColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: MMSColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResourceCard(_ResourceItem resource) {
    final isAttention = resource.availability == 'Low stock';
    final statusColor = isAttention ? MMSColors.warning : MMSColors.success;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        leading: CircleAvatar(
          backgroundColor: MMSColors.ice,
          foregroundColor: MMSColors.navy,
          child: Icon(resource.icon),
        ),
        title: Text(
          resource.name,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text('${resource.category}  •  ${resource.quantity}'),
        trailing: Text(
          resource.availability,
          style: TextStyle(
            color: statusColor,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _ResourceItem {
  final String name;
  final String category;
  final String availability;
  final String quantity;
  final IconData icon;

  const _ResourceItem({
    required this.name,
    required this.category,
    required this.availability,
    required this.quantity,
    required this.icon,
  });
}
