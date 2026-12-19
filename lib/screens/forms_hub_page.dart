import 'package:flutter/material.dart';
import 'form1_plot_approach.dart';

class FormsHubPage extends StatelessWidget {
  final String gridNumber;

  const FormsHubPage({super.key, required this.gridNumber});

  @override
  Widget build(BuildContext context) {
    final primaryGreen = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Survey Forms'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Active grid badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: primaryGreen.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: primaryGreen.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.grid_view_rounded, color: primaryGreen),
                  const SizedBox(width: 10),
                  Text(
                    'Active Grid: $gridNumber',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: primaryGreen,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Form 1 (Active)
            _FormTile(
              title: 'Form 1',
              subtitle: 'Plot Approach & Basic Details',
              icon: Icons.assignment_outlined,
              isAvailable: true,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => Form1PlotApproachPage(
                      gridNumber: gridNumber,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),

            // Form 2 (Placeholder for Hari Om)
            _FormTile(
              title: 'Form 2',
              subtitle: 'Coming soon (assigned to teammate)',
              icon: Icons.description_outlined,
              isAvailable: false,
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Form 2 is not added yet.')),
                );
              },
            ),
            const SizedBox(height: 12),

            // Form 3 (Placeholder for Hari Om)
            _FormTile(
              title: 'Form 3',
              subtitle: 'Coming soon (assigned to teammate)',
              icon: Icons.fact_check_outlined,
              isAvailable: false,
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Form 3 is not added yet.')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _FormTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isAvailable;
  final VoidCallback onTap;

  const _FormTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isAvailable,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primaryGreen = Theme.of(context).colorScheme.primary;

    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFC8D5C8)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: isAvailable
              ? primaryGreen.withValues(alpha: 0.12)
              : Colors.grey.shade200,
          child: Icon(
            icon,
            color: isAvailable ? primaryGreen : Colors.grey,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: isAvailable ? Colors.black87 : Colors.black45,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 13),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios_rounded,
          size: 16,
          color: isAvailable ? primaryGreen : Colors.grey.shade400,
        ),
        onTap: onTap,
      ),
    );
  }
}