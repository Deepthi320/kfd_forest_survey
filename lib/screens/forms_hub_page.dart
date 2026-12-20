import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'form1_plot_approach.dart';
import 'form2_page.dart';
import 'form3_page.dart';

class FormsHubPage extends StatefulWidget {
  final String gridNumber;

  const FormsHubPage({super.key, required this.gridNumber});

  @override
  State<FormsHubPage> createState() => _FormsHubPageState();
}

class _FormsHubPageState extends State<FormsHubPage> {
  String? _form1Status;
  String? _form2Status;
  String? _form3Status;
  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    _loadStatuses();
  }

  Future<void> _loadStatuses() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _form1Status = prefs.getString('status_form1_${widget.gridNumber}');
      _form2Status = prefs.getString('status_form2_${widget.gridNumber}');
      _form3Status = prefs.getString('status_form3_${widget.gridNumber}');
    });
  }

  Future<void> _openForm(Widget page) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
    _loadStatuses();
  }

  String _escapeCsv(String value) {
    final escaped = value.replaceAll('"', '""');
    if (escaped.contains(',') || escaped.contains('\n') || escaped.contains('"')) {
      return '"$escaped"';
    }
    return escaped;
  }

  void _addMapRows(List<String> rows, String section, Map<String, dynamic> map) {
    map.forEach((key, value) {
      if (value is List) {
        if (value.isEmpty) return;
        if (value.first is Map) {
          for (int i = 0; i < value.length; i++) {
            final item = value[i] as Map<String, dynamic>;
            item.forEach((subKey, subVal) {
              rows.add([
                _escapeCsv(section),
                _escapeCsv('${key}_${i + 1}.$subKey'),
                _escapeCsv(subVal?.toString() ?? ''),
              ].join(','));
            });
          }
        } else {
          rows.add([
            _escapeCsv(section),
            _escapeCsv(key),
            _escapeCsv(value.join(' | ')),
          ].join(','));
        }
      } else {
        rows.add([
          _escapeCsv(section),
          _escapeCsv(key),
          _escapeCsv(value?.toString() ?? ''),
        ].join(','));
      }
    });
  }

  Future<void> _exportCsv() async {
    setState(() => _isExporting = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final grid = widget.gridNumber;
      final draftKeys = prefs
          .getKeys()
          .where((k) => k.startsWith('draft_') && k.contains(grid))
          .toList()
        ..sort();

      if (draftKeys.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No saved drafts or submissions found for this grid.'),
          ),
        );
        return;
      }

      final rows = <String>[
        'Grid,Form / Sub-plot,Field,Value',
      ];

      for (final key in draftKeys) {
        final raw = prefs.getString(key);
        if (raw == null || raw.isEmpty) continue;
        final section = key.replaceFirst('draft_', '');
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          final sectionRows = <String>[];
          _addMapRows(sectionRows, section, decoded);
          for (final r in sectionRows) {
            rows.add('${_escapeCsv(grid)},$r');
          }
        }
      }

      final dir = await getTemporaryDirectory();
      final safeGrid = grid.replaceAll(RegExp(r'[^\w\-]'), '_');
      final file = File('${dir.path}/KFD_Survey_$safeGrid.csv');
      await file.writeAsString(rows.join('\n'));

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'text/csv')],
          subject: 'KFD Forest Survey - $grid',
          text: 'Survey CSV export for Grid $grid',
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Export failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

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
                    'Active Grid: ${widget.gridNumber}',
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

            // Form 1
            _FormTile(
              title: 'Form 1',
              subtitle: 'Plot Approach & Basic Details',
              icon: Icons.assignment_outlined,
              status: _form1Status,
              onTap: () => _openForm(
                Form1PlotApproachPage(gridNumber: widget.gridNumber),
              ),
            ),
            const SizedBox(height: 12),

            // Form 2
            _FormTile(
              title: 'Form 2',
              subtitle: 'Plot Description (60 m radius)',
              icon: Icons.description_outlined,
              status: _form2Status,
              onTap: () => _openForm(
                Form2Page(gridNumber: widget.gridNumber),
              ),
            ),
            const SizedBox(height: 12),

            // Form 3
            _FormTile(
              title: 'Form 3',
              subtitle: 'Plot Enumeration & Sample Tree Form',
              icon: Icons.fact_check_outlined,
              status: _form3Status,
              onTap: () => _openForm(
                Form3Page(gridNumber: widget.gridNumber),
              ),
            ),
            const SizedBox(height: 24),

            // Export CSV Button
            ElevatedButton.icon(
              onPressed: _isExporting ? null : _exportCsv,
              icon: _isExporting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.file_download_outlined),
              label: Text(
                _isExporting ? 'Exporting...' : 'Export Survey Data (CSV)',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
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
  final String? status;
  final VoidCallback onTap;

  const _FormTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.status,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primaryGreen = Theme.of(context).colorScheme.primary;
    final isSubmitted = status == 'Submitted';
    final isDraft = status == 'Draft';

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
          backgroundColor: primaryGreen.withValues(alpha: 0.12),
          child: Icon(icon, color: primaryGreen),
        ),
        title: Row(
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            if (isSubmitted || isDraft) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: isSubmitted
                      ? Colors.green.shade100
                      : Colors.amber.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  status!,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isSubmitted
                        ? Colors.green.shade800
                        : Colors.amber.shade900,
                  ),
                ),
              ),
            ],
          ],
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 13),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios_rounded,
          size: 16,
          color: primaryGreen,
        ),
        onTap: onTap,
      ),
    );
  }
}