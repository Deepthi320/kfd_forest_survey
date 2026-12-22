import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/photo_attachment_section.dart';

class _NtfpEntry {
  _NtfpEntry();

  final TextEditingController code = TextEditingController();
  final TextEditingController name = TextEditingController();
  final TextEditingController c0to2 = TextEditingController();
  final TextEditingController c2to5 = TextEditingController();
  final TextEditingController c5to8 = TextEditingController();
  final TextEditingController c8plus = TextEditingController();
  String habit = 'H'; // H = Herb, S = Shrub, C = Climber

  Map<String, dynamic> toMap() => {
        'code': code.text,
        'name': name.text,
        'habit': habit,
        'c0to2': c0to2.text,
        'c2to5': c2to5.text,
        'c5to8': c5to8.text,
        'c8plus': c8plus.text,
      };

  factory _NtfpEntry.fromMap(Map<String, dynamic> map) {
    final e = _NtfpEntry();
    e.code.text = map['code'] ?? '';
    e.name.text = map['name'] ?? '';
    e.habit = map['habit'] ?? 'H';
    e.c0to2.text = map['c0to2'] ?? '';
    e.c2to5.text = map['c2to5'] ?? '';
    e.c5to8.text = map['c5to8'] ?? '';
    e.c8plus.text = map['c8plus'] ?? '';
    return e;
  }

  void dispose() {
    for (final c in [code, name, c0to2, c2to5, c5to8, c8plus]) {
      c.dispose();
    }
  }
}

class _RegenEntry {
  _RegenEntry();

  final TextEditingController code = TextEditingController();
  final TextEditingController name = TextEditingController();
  final TextEditingController dbh = TextEditingController();
  final TextEditingController plantCount = TextEditingController();
  String status = 'A'; // A = Alive, D = Dead
  String? category; // 1, 2, 3

  Map<String, dynamic> toMap() => {
        'code': code.text,
        'name': name.text,
        'dbh': dbh.text,
        'status': status,
        'plantCount': plantCount.text,
        'category': category,
      };

  factory _RegenEntry.fromMap(Map<String, dynamic> map) {
    final e = _RegenEntry();
    e.code.text = map['code'] ?? '';
    e.name.text = map['name'] ?? '';
    e.dbh.text = map['dbh'] ?? '';
    e.status = map['status'] ?? 'A';
    e.plantCount.text = map['plantCount'] ?? '';
    e.category = map['category'];
    return e;
  }

  void dispose() {
    for (final c in [code, name, dbh, plantCount]) {
      c.dispose();
    }
  }
}

class Form4Page extends StatefulWidget {
  final String gridNumber;

  const Form4Page({super.key, required this.gridNumber});

  @override
  State<Form4Page> createState() => _Form4PageState();
}

class _Form4PageState extends State<Form4Page> {
  final _formKey = GlobalKey<FormState>();

  static const _forestGreen = Color(0xFF1B5E20);
  static const _bgColor = Color(0xFFF3F6F3);
  static const _cardBorder = Color(0xFFD6E0D6);

  String _subPlot = '1';

  final _divisionCtrl = TextEditingController();
  final _rangeCtrl = TextEditingController();
  final _forestNameCtrl = TextEditingController();
  final _latCtrl = TextEditingController();
  final _longCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _crewLeaderCtrl = TextEditingController();

  final List<_NtfpEntry> _ntfpList = [_NtfpEntry()];
  final List<_RegenEntry> _regenList = [_RegenEntry()];
  List<String> _photoPaths = [];

  String get _draftKey => 'draft_form4_${widget.gridNumber}_$_subPlot';
  String get _statusKey => 'status_form4_${widget.gridNumber}';

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _dateCtrl.text =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
    _loadDraft();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() {
        final dd = picked.day.toString().padLeft(2, '0');
        final mm = picked.month.toString().padLeft(2, '0');
        _dateCtrl.text = '$dd/$mm/${picked.year}';
      });
    }
  }

  Map<String, dynamic> _toMap() => {
        'division': _divisionCtrl.text,
        'range': _rangeCtrl.text,
        'forestName': _forestNameCtrl.text,
        'lat': _latCtrl.text,
        'long': _longCtrl.text,
        'date': _dateCtrl.text,
        'crewLeader': _crewLeaderCtrl.text,
        'ntfp': _ntfpList.map((e) => e.toMap()).toList(),
        'regen': _regenList.map((e) => e.toMap()).toList(),
        'photoPaths': _photoPaths,
      };

  Future<void> _loadDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_draftKey);

    for (final e in _ntfpList) {
      e.dispose();
    }
    for (final e in _regenList) {
      e.dispose();
    }

    if (raw == null) {
      setState(() {
        _ntfpList
          ..clear()
          ..add(_NtfpEntry());
        _regenList
          ..clear()
          ..add(_RegenEntry());
        _photoPaths = [];
      });
      return;
    }

    final data = jsonDecode(raw) as Map<String, dynamic>;
    final ntfp = (data['ntfp'] as List<dynamic>? ?? [])
        .map((e) => _NtfpEntry.fromMap(e as Map<String, dynamic>))
        .toList();
    final regen = (data['regen'] as List<dynamic>? ?? [])
        .map((e) => _RegenEntry.fromMap(e as Map<String, dynamic>))
        .toList();

    setState(() {
      _divisionCtrl.text = data['division'] ?? '';
      _rangeCtrl.text = data['range'] ?? '';
      _forestNameCtrl.text = data['forestName'] ?? '';
      _latCtrl.text = data['lat'] ?? '';
      _longCtrl.text = data['long'] ?? '';
      if ((data['date'] ?? '').toString().isNotEmpty) {
        _dateCtrl.text = data['date'];
      }
      _crewLeaderCtrl.text = data['crewLeader'] ?? '';
      _ntfpList
        ..clear()
        ..addAll(ntfp.isEmpty ? [_NtfpEntry()] : ntfp);
      _regenList
        ..clear()
        ..addAll(regen.isEmpty ? [_RegenEntry()] : regen);
      _photoPaths = List<String>.from(data['photoPaths'] ?? []);
    });
  }

  Future<void> _saveDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_draftKey, jsonEncode(_toMap()));
    await prefs.setString(_statusKey, 'Draft');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Form 4 (Sub-plot $_subPlot) saved as draft.')),
    );
  }

  Future<void> _submitForm() async {
    final missing = <String>[];
    if (_forestNameCtrl.text.trim().isEmpty) missing.add('Forest Name');
    if (_crewLeaderCtrl.text.trim().isEmpty) missing.add('Crew Leader (name)');

    if (missing.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please fill required (*) fields: ${missing.join(', ')}'),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    _formKey.currentState?.validate();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_draftKey, jsonEncode(_toMap()));
    await prefs.setString(_statusKey, 'Pending Sync');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Form 4 (Sub-plot $_subPlot) submitted offline (Pending Sync)!'),
      ),
    );
    Navigator.pop(context, true);
  }

  Widget _sectionCard(String title, List<Widget> children) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _cardBorder),
        ),
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            initiallyExpanded: false,
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            title: Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: _forestGreen,
              ),
            ),
            iconColor: _forestGreen,
            collapsedIconColor: _forestGreen,
            children: [
              const Divider(height: 1, color: Color(0xFFE3EAE3)),
              const SizedBox(height: 12),
              ...children,
            ],
          ),
        ),
      );

  Widget _label(String text, {bool required = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: RichText(
          text: TextSpan(
            text: text,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2933),
            ),
            children: required
                ? const [
                    TextSpan(
                      text: ' *',
                      style: TextStyle(color: Colors.red),
                    ),
                  ]
                : const [],
          ),
        ),
      );

  Widget _field(
    String label,
    TextEditingController ctrl, {
    TextInputType type = TextInputType.text,
    bool required = false,
    bool digitsOnly = false,
    String? hint,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _label(label, required: required),
            TextFormField(
              controller: ctrl,
              keyboardType: type,
              inputFormatters: [
                if (digitsOnly)
                  FilteringTextInputFormatter.digitsOnly
                else if (type == TextInputType.number)
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              decoration: InputDecoration(
                hintText: hint,
                hintStyle:
                    const TextStyle(color: Color(0xFF7B8794), fontSize: 14),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFCBD2D9)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFCBD2D9)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: _forestGreen, width: 1.5),
                ),
              ),
              validator: required
                  ? (v) => (v == null || v.trim().isEmpty) ? 'Required' : null
                  : null,
            ),
          ],
        ),
      );

  Widget _dateField(String label, TextEditingController ctrl) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _label(label),
            TextFormField(
              controller: ctrl,
              readOnly: true,
              onTap: _pickDate,
              decoration: InputDecoration(
                hintText: 'Select date',
                hintStyle:
                    const TextStyle(color: Color(0xFF7B8794), fontSize: 14),
                suffixIcon: const Icon(
                  Icons.calendar_today_rounded,
                  color: _forestGreen,
                  size: 18,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFCBD2D9)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFCBD2D9)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: _forestGreen, width: 1.5),
                ),
              ),
            ),
          ],
        ),
      );

  Widget _dropdown(
    String label,
    String? value,
    List<String> items,
    ValueChanged<String?> onChanged, {
    String hint = 'Select',
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _label(label),
            DropdownButtonFormField<String>(
              value: value,
              isExpanded: true,
              hint: Text(
                hint,
                style: const TextStyle(color: Color(0xFF7B8794), fontSize: 14),
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFCBD2D9)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFCBD2D9)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: _forestGreen, width: 1.5),
                ),
              ),
              items: items
                  .map((e) => DropdownMenuItem(
                        value: e,
                        child: Text(e, overflow: TextOverflow.ellipsis),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => onChanged(v)),
            ),
          ],
        ),
      );

  Widget _buildNtfpCard(int index) {
    final e = _ntfpList[index];
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAF7),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'NTFP Entry #${index + 1}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: _forestGreen,
                ),
              ),
              if (_ntfpList.length > 1)
                IconButton(
                  onPressed: () {
                    setState(() {
                      e.dispose();
                      _ntfpList.removeAt(index);
                    });
                  },
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: _field('Species name', e.name, hint: 'Botanical / local'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _field('Code', e.code, hint: 'Code'),
              ),
            ],
          ),
          _dropdown(
            'Habit (H=Herb, S=Shrub, C=Climber)',
            e.habit,
            const ['H', 'S', 'C'],
            (v) => e.habit = v ?? 'H',
          ),
          _label('No. of plants by collar diameter class'),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _field('0-2 cm', e.c0to2,
                    hint: '0', type: TextInputType.number, digitsOnly: true),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _field('2-5 cm', e.c2to5,
                    hint: '0', type: TextInputType.number, digitsOnly: true),
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _field('5-8 cm', e.c5to8,
                    hint: '0', type: TextInputType.number, digitsOnly: true),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _field('8+ cm', e.c8plus,
                    hint: '0', type: TextInputType.number, digitsOnly: true),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRegenCard(int index) {
    final e = _regenList[index];
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAF7),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Regeneration Entry #${index + 1}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: _forestGreen,
                ),
              ),
              if (_regenList.length > 1)
                IconButton(
                  onPressed: () {
                    setState(() {
                      e.dispose();
                      _regenList.removeAt(index);
                    });
                  },
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: _field('Species name', e.name, hint: 'Botanical / local'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _field('Code', e.code, hint: 'Code'),
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _field('DBH (cm)', e.dbh,
                    hint: 'cm', type: TextInputType.number),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _dropdown('Status (A/D)', e.status, const ['A', 'D'],
                    (v) => e.status = v ?? 'A'),
              ),
            ],
          ),
          _dropdown(
            'No. of trees (Category of regeneration)',
            e.category,
            const ['1', '2', '3'],
            (v) => e.category = v,
            hint: 'Select category (1, 2, or 3)',
          ),
          if (e.category != null)
            _field(
              'Enter count for Category ${e.category}',
              e.plantCount,
              hint: 'Enter integer value',
              type: TextInputType.number,
              digitsOnly: true,
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    for (final c in [
      _divisionCtrl, _rangeCtrl, _forestNameCtrl, _latCtrl, _longCtrl,
      _dateCtrl, _crewLeaderCtrl,
    ]) {
      c.dispose();
    }
    for (final e in _ntfpList) {
      e.dispose();
    }
    for (final e in _regenList) {
      e.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        title: const Text('Form 4: NTFP & Regeneration'),
        backgroundColor: _forestGreen,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFE5EFE5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFB8CEB8)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Grid Number: ${widget.gridNumber}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: _forestGreen,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'NWPC 2023 • Micro-plots 5 m East (90°): Herbs 0.6 m, Shrubs/Regen 1.7 m',
                    style: TextStyle(fontSize: 12, color: Color(0xFF4B5E4B)),
                  ),
                ],
              ),
            ),

            _sectionCard('General & Sub-plot Details', [
              _dropdown(
                'Sub-plot No.',
                _subPlot,
                const ['1', '2', '3', '4'],
                (v) {
                  if (v != null && v != _subPlot) {
                    _subPlot = v;
                    _loadDraft();
                  }
                },
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _field('Division', _divisionCtrl,
                        hint: 'Enter division'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _field('Range', _rangeCtrl, hint: 'Enter range'),
                  ),
                ],
              ),
              _field('Forest Name', _forestNameCtrl,
                  hint: 'Enter forest name', required: true),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _field('Latitude (N)', _latCtrl,
                        hint: 'e.g., 17.752268', type: TextInputType.number),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _field('Longitude (E)', _longCtrl,
                        hint: 'e.g., 77.010197', type: TextInputType.number),
                  ),
                ],
              ),
            ]),

            _sectionCard('NTFP: Herbs, Shrubs & Climbers (${_ntfpList.length})', [
              for (int i = 0; i < _ntfpList.length; i++) _buildNtfpCard(i),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => setState(() => _ntfpList.add(_NtfpEntry())),
                  icon: const Icon(Icons.add),
                  label: const Text('Add NTFP Species'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _forestGreen,
                    side: const BorderSide(color: _forestGreen),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ]),

            _sectionCard('Regeneration: Trees (${_regenList.length})', [
              for (int i = 0; i < _regenList.length; i++) _buildRegenCard(i),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => setState(() => _regenList.add(_RegenEntry())),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Regeneration Species'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _forestGreen,
                    side: const BorderSide(color: _forestGreen),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ]),

            _sectionCard('Sign-off', [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _dateField('Date', _dateCtrl)),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: _field('Crew Leader (name)', _crewLeaderCtrl,
                        hint: 'Enter crew leader name', required: true),
                  ),
                ],
              ),
            ]),

            PhotoAttachmentSection(
              photoPaths: _photoPaths,
              onChanged: (paths) => setState(() => _photoPaths = paths),
            ),

            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _saveDraft,
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Save as Draft'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _forestGreen,
                      side: const BorderSide(color: _forestGreen),
                      backgroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _submitForm,
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Save & Submit'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _forestGreen,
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
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}