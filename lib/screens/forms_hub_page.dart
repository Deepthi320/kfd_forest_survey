import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'form1_plot_approach.dart';
import 'form2_page.dart';
import 'form3_page.dart';
import 'form4_page.dart';
import 'form5_page.dart';
import 'form6_page.dart';
import 'form7_page.dart';
import 'form8_page.dart';
import 'form9_page.dart';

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
  String? _form4Status;
  String? _form5Status;
  String? _form6Status;
  String? _form7Status;
  String? _form8Status;
  String? _form9Status;
  bool _isSyncing = false;
  bool _isSubmittingAll = false;

  static const _formKeys = [
    'form1',
    'form2',
    'form3',
    'form4',
    'form5',
    'form6',
    'form7',
    'form8',
    'form9',
  ];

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
      _form4Status = prefs.getString('status_form4_${widget.gridNumber}');
      _form5Status = prefs.getString('status_form5_${widget.gridNumber}');
      _form6Status = prefs.getString('status_form6_${widget.gridNumber}');
      _form7Status = prefs.getString('status_form7_${widget.gridNumber}');
      _form8Status = prefs.getString('status_form8_${widget.gridNumber}');
      _form9Status = prefs.getString('status_form9_${widget.gridNumber}');
    });
  }

  Future<void> _openForm(Widget page) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
    _loadStatuses();
  }

  bool _isPendingSync(String? status) =>
      status == 'Pending Sync' || status == 'Submitted';

  int get _pendingSyncCount {
    int count = 0;
    for (final s in [
      _form1Status,
      _form2Status,
      _form3Status,
      _form4Status,
      _form5Status,
      _form6Status,
      _form7Status,
      _form8Status,
      _form9Status,
    ]) {
      if (_isPendingSync(s)) count++;
    }
    return count;
  }

  bool get _hasAnyStartedForm => [
        _form1Status,
        _form2Status,
        _form3Status,
        _form4Status,
        _form5Status,
        _form6Status,
        _form7Status,
        _form8Status,
        _form9Status,
      ].any((s) => s != null && s.isNotEmpty);

  Future<void> _submitAllForms() async {
    if (!_hasAnyStartedForm) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill and save at least one form before submitting.'),
        ),
      );
      return;
    }

    setState(() => _isSubmittingAll = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final grid = widget.gridNumber;
      int updated = 0;

      for (final formKey in _formKeys) {
        final key = 'status_${formKey}_$grid';
        final current = prefs.getString(key);
        if (current != null && current.isNotEmpty && current != 'Synced') {
          await prefs.setString(key, 'Pending Sync');
          updated++;
        }
      }

      await _loadStatuses();
      if (!mounted) return;

      if (updated > 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '$updated form(s) submitted offline and marked Pending Sync.',
            ),
            backgroundColor: Colors.green.shade700,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('All saved forms are already synced.'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Submit failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSubmittingAll = false);
    }
  }

  Future<void> _syncData() async {
    final pending = _pendingSyncCount;
    if (pending == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No pending forms to sync. Submit forms first.'),
        ),
      );
      return;
    }

    setState(() => _isSyncing = true);
    try {
      await Future.delayed(const Duration(seconds: 1));

      final prefs = await SharedPreferences.getInstance();
      final grid = widget.gridNumber;
      int syncedCount = 0;

      for (final formKey in _formKeys) {
        final key = 'status_${formKey}_$grid';
        final current = prefs.getString(key);
        if (_isPendingSync(current)) {
          await prefs.setString(key, 'Synced');
          syncedCount++;
        }
      }

      await _loadStatuses();
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Successfully synced $syncedCount form(s) for Grid $grid.',
          ),
          backgroundColor: Colors.green.shade700,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sync failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryGreen = Theme.of(context).colorScheme.primary;
    final pendingCount = _pendingSyncCount;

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
                  Expanded(
                    child: Text(
                      'Active Grid: ${widget.gridNumber}',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: primaryGreen,
                      ),
                    ),
                  ),
                  if (pendingCount > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$pendingCount pending',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.orange.shade900,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),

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

            _FormTile(
              title: 'Form 3',
              subtitle: 'Plot Enumeration & Sample Tree Form',
              icon: Icons.fact_check_outlined,
              status: _form3Status,
              onTap: () => _openForm(
                Form3Page(gridNumber: widget.gridNumber),
              ),
            ),
            const SizedBox(height: 12),

            _FormTile(
              title: 'Form 4',
              subtitle: 'NTFP & Regeneration Form',
              icon: Icons.grass_outlined,
              status: _form4Status,
              onTap: () => _openForm(
                Form4Page(gridNumber: widget.gridNumber),
              ),
            ),
            const SizedBox(height: 12),

            _FormTile(
              title: 'Form 5',
              subtitle: 'Shrubs, Climbers & Herbs Biomass',
              icon: Icons.eco_outlined,
              status: _form5Status,
              onTap: () => _openForm(
                Form5Page(gridNumber: widget.gridNumber),
              ),
            ),
            const SizedBox(height: 12),

            _FormTile(
              title: 'Form 6',
              subtitle: 'Stump, Dead Wood & Woody Litter',
              icon: Icons.forest_outlined,
              status: _form6Status,
              onTap: () => _openForm(
                Form6Page(gridNumber: widget.gridNumber),
              ),
            ),
            const SizedBox(height: 12),

            _FormTile(
              title: 'Form 7',
              subtitle: 'Soil & Forest Floor Carbon',
              icon: Icons.layers_outlined,
              status: _form7Status,
              onTap: () => _openForm(
                Form7Page(gridNumber: widget.gridNumber),
              ),
            ),
            const SizedBox(height: 12),

            _FormTile(
              title: 'Form 8',
              subtitle: 'Bamboo (Non-Clump Forming)',
              icon: Icons.nature_outlined,
              status: _form8Status,
              onTap: () => _openForm(
                Form8Page(gridNumber: widget.gridNumber),
              ),
            ),
            const SizedBox(height: 12),

            _FormTile(
              title: 'Form 9',
              subtitle: 'Bamboo Clump Analysis',
              icon: Icons.park_outlined,
              status: _form9Status,
              onTap: () => _openForm(
                Form9Page(gridNumber: widget.gridNumber),
              ),
            ),
            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isSubmittingAll || _isSyncing
                        ? null
                        : _submitAllForms,
                    icon: _isSubmittingAll
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check_circle_outline),
                    label: Text(
                      _isSubmittingAll ? 'Submitting...' : 'Submit All',
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: primaryGreen,
                      side: BorderSide(color: primaryGreen, width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isSyncing || _isSubmittingAll
                        ? null
                        : _syncData,
                    icon: _isSyncing
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.sync_rounded),
                    label: Text(
                      _isSyncing
                          ? 'Syncing...'
                          : pendingCount > 0
                              ? 'Sync ($pendingCount)'
                              : 'Sync Data',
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
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              'Save or submit forms offline in the field. Tap Sync Data when internet is available.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.black54),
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
    final hasStatus = status != null && status!.isNotEmpty;

    Color badgeBg;
    Color badgeText;

    switch (status) {
      case 'Synced':
        badgeBg = Colors.green.shade100;
        badgeText = Colors.green.shade800;
        break;
      case 'Pending Sync':
      case 'Submitted':
        badgeBg = Colors.orange.shade100;
        badgeText = Colors.orange.shade900;
        break;
      case 'Draft':
        badgeBg = Colors.amber.shade100;
        badgeText = Colors.amber.shade900;
        break;
      default:
        badgeBg = Colors.grey.shade200;
        badgeText = Colors.grey.shade700;
    }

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
            if (hasStatus) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  status!,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: badgeText,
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