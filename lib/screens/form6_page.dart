import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/photo_attachment_section.dart';

class _StumpEntry {
  _StumpEntry();

  final TextEditingController subPlot = TextEditingController();
  final TextEditingController species = TextEditingController();
  String status = 'A'; // A = Alive, D = Dead
  final TextEditingController diaCm = TextEditingController();
  final TextEditingController heightCm = TextEditingController();

  Map<String, dynamic> toMap() => {
        'subPlot': subPlot.text,
        'species': species.text,
        'status': status,
        'diaCm': diaCm.text,
        'heightCm': heightCm.text,
      };

  factory _StumpEntry.fromMap(Map<String, dynamic> map) {
    final e = _StumpEntry();
    e.subPlot.text = map['subPlot']?.toString() ?? '';
    e.species.text = map['species'] ?? '';
    e.status = map['status'] ?? 'A';
    e.diaCm.text = map['diaCm'] ?? '';
    e.heightCm.text = map['heightCm'] ?? '';
    return e;
  }

  void dispose() {
    for (final c in [subPlot, species, diaCm, heightCm]) {
      c.dispose();
    }
  }
}

class _DeadWoodEntry {
  _DeadWoodEntry();

  final TextEditingController subPlot = TextEditingController();
  final TextEditingController species = TextEditingController();
  final TextEditingController lengthCm = TextEditingController();
  final TextEditingController girthCm = TextEditingController();

  Map<String, dynamic> toMap() => {
        'subPlot': subPlot.text,
        'species': species.text,
        'lengthCm': lengthCm.text,
        'girthCm': girthCm.text,
      };

  factory _DeadWoodEntry.fromMap(Map<String, dynamic> map) {
    final e = _DeadWoodEntry();
    e.subPlot.text = map['subPlot']?.toString() ?? '';
    e.species.text = map['species'] ?? '';
    e.lengthCm.text = map['lengthCm'] ?? '';
    e.girthCm.text = map['girthCm'] ?? '';
    return e;
  }

  void dispose() {
    for (final c in [subPlot, species, lengthCm, girthCm]) {
      c.dispose();
    }
  }
}

class Form6Page extends StatefulWidget {
  final String gridNumber;

  const Form6Page({super.key, required this.gridNumber});

  @override
  State<Form6Page> createState() => _Form6PageState();
}

class _Form6PageState extends State<Form6Page> {
  final _formKey = GlobalKey<FormState>();

  static const _forestGreen = Color(0xFF1B5E20);
  static const _bgColor = Color(0xFFF3F6F3);
  static const _cardBorder = Color(0xFFD6E0D6);

  final _divisionCtrl = TextEditingController();
  final _rangeCtrl = TextEditingController();
  final _forestCtrl = TextEditingController();
  final _latCtrl = TextEditingController();
  final _longCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _crewLeaderCtrl = TextEditingController();

  String _deadWoodPresence = 'Present';

  final List<_StumpEntry> _stumps = [_StumpEntry()];
  final List<_DeadWoodEntry> _deadWoods = [_DeadWoodEntry()];
  final List<TextEditingController> _woodyLitterCtrls =
      List.generate(4, (_) => TextEditingController());
  List<String> _photoPaths = [];

  String get _draftKey => 'draft_form6_${widget.gridNumber}';
  String get _statusKey => 'status_form6_${widget.gridNumber}';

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
        'forest': _forestCtrl.text,
        'lat': _latCtrl.text,
        'long': _longCtrl.text,
        'deadWoodPresence': _deadWoodPresence,
        'stumps': _stumps.map((e) => e.toMap()).toList(),
        'deadWoods': _deadWoods.map((e) => e.toMap()).toList(),
        'woodyLitter': _woodyLitterCtrls.map((c) => c.text).toList(),
        'date': _dateCtrl.text,
        'crewLeader': _crewLeaderCtrl.text,
        'photoPaths': _photoPaths,
      };

  Future<void> _loadDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_draftKey);
    if (raw == null) return;

    final data = jsonDecode(raw) as Map<String, dynamic>;
    final stumps = (data['stumps'] as List<dynamic>? ?? [])
        .map((e) => _StumpEntry.fromMap(e as Map<String, dynamic>))
        .toList();
    final deadWoods = (data['deadWoods'] as List<dynamic>? ?? [])
        .map((e) => _DeadWoodEntry.fromMap(e as Map<String, dynamic>))
        .toList();
    final litter = List<String>.from(data['woodyLitter'] ?? []);

    for (final e in _stumps) {
      e.dispose();
    }
    for (final e in _deadWoods) {
      e.dispose();
    }

    setState(() {
      _divisionCtrl.text = data['division'] ?? '';
      _rangeCtrl.text = data['range'] ?? '';
      _forestCtrl.text = data['forest'] ?? '';
      _latCtrl.text = data['lat'] ?? '';
      _longCtrl.text = data['long'] ?? '';
      _deadWoodPresence = data['deadWoodPresence'] ?? 'Present';
      _stumps
        ..clear()
        ..addAll(stumps.isEmpty ? [_StumpEntry()] : stumps);
      _deadWoods
        ..clear()
        ..addAll(deadWoods.isEmpty ? [_DeadWoodEntry()] : deadWoods);
      for (int i = 0; i < 4 && i < litter.length; i++) {
        _woodyLitterCtrls[i].text = litter[i];
      }
      if ((data['date'] ?? '').toString().isNotEmpty) {
        _dateCtrl.text = data['date'];
      }
      _crewLeaderCtrl.text = data['crewLeader'] ?? '';
      _photoPaths = List<String>.from(data['photoPaths'] ?? []);
    });
  }

  Future<void> _saveDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_draftKey, jsonEncode(_toMap()));
    await prefs.setString(_statusKey, 'Draft');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Form 6 saved as draft.')),
    );
  }

  Future<void> _submitForm() async {
    final missing = <String>[];
    if (_forestCtrl.text.trim().isEmpty) missing.add('Forest');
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
      const SnackBar(content: Text('Form 6 submitted offline (Pending Sync)!')),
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

  Widget _buildStumpCard(int index) {
    final e = _stumps[index];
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
                'Stump #${index + 1}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: _forestGreen,
                ),
              ),
              if (_stumps.length > 1)
                IconButton(
                  onPressed: () {
                    setState(() {
                      e.dispose();
                      _stumps.removeAt(index);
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
                child: _field(
                  'Sub-plot No.',
                  e.subPlot,
                  hint: 'Enter number',
                  type: TextInputType.number,
                  digitsOnly: true,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _dropdown(
                  'Status (A/D)',
                  e.status,
                  const ['A', 'D'],
                  (v) => e.status = v ?? 'A',
                ),
              ),
            ],
          ),
          _field('Species', e.species, hint: 'Botanical / local'),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _field('Dia (cm)', e.diaCm,
                    hint: 'cm', type: TextInputType.number),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _field('Height (cm)', e.heightCm,
                    hint: 'cm', type: TextInputType.number),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDeadWoodCard(int index) {
    final e = _deadWoods[index];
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
                'Dead Wood #${index + 1}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: _forestGreen,
                ),
              ),
              if (_deadWoods.length > 1)
                IconButton(
                  onPressed: () {
                    setState(() {
                      e.dispose();
                      _deadWoods.removeAt(index);
                    });
                  },
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          const SizedBox(height: 8),
          _field(
            'Sub-plot No.',
            e.subPlot,
            hint: 'Enter number',
            type: TextInputType.number,
            digitsOnly: true,
          ),
          _field('Species', e.species, hint: 'Botanical / local'),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _field('Length of log (cm)', e.lengthCm,
                    hint: 'cm', type: TextInputType.number),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _field('Girth (cm)', e.girthCm,
                    hint: 'cm', type: TextInputType.number),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    for (final c in [
      _divisionCtrl,
      _rangeCtrl,
      _forestCtrl,
      _latCtrl,
      _longCtrl,
      _dateCtrl,
      _crewLeaderCtrl,
      ..._woodyLitterCtrls,
    ]) {
      c.dispose();
    }
    for (final e in _stumps) {
      e.dispose();
    }
    for (final e in _deadWoods) {
      e.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        title: const Text('Form 6: Stump & Dead Wood'),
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
                    'NWPC 2023 • Stump & dead wood 2.8 m radius; Woody litter 1.7 m radius',
                    style: TextStyle(fontSize: 12, color: Color(0xFF4B5E4B)),
                  ),
                ],
              ),
            ),

            _sectionCard('General Details', [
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
              _field('Forest', _forestCtrl,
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
              _dropdown(
                'Presence of dead wood information (17)',
                _deadWoodPresence,
                const ['Present', 'Absent'],
                (v) => _deadWoodPresence = v ?? 'Present',
              ),
            ]),

            _sectionCard('Stump Information (${_stumps.length})', [
              for (int i = 0; i < _stumps.length; i++) _buildStumpCard(i),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => setState(() => _stumps.add(_StumpEntry())),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Stump Entry'),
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

            if (_deadWoodPresence == 'Present')
              _sectionCard('Dead Wood Information (${_deadWoods.length})', [
                for (int i = 0; i < _deadWoods.length; i++)
                  _buildDeadWoodCard(i),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        setState(() => _deadWoods.add(_DeadWoodEntry())),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Dead Wood Entry'),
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

            _sectionCard('Woody Litter (branches < 5 cm)', [
              for (int i = 0; i < 4; i++)
                _field(
                  'Sub-plot ${i + 1} Weight (kg)',
                  _woodyLitterCtrls[i],
                  hint: 'kg',
                  type: TextInputType.number,
                ),
            ]),

            _sectionCard('Sign-off', [
              _dateField('Date', _dateCtrl),
              _field('Crew Leader (name)', _crewLeaderCtrl,
                  hint: 'Enter crew leader name', required: true),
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