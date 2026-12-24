import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/photo_attachment_section.dart';

class Form7Page extends StatefulWidget {
  final String gridNumber;

  const Form7Page({super.key, required this.gridNumber});

  @override
  State<Form7Page> createState() => _Form7PageState();
}

class _Form7PageState extends State<Form7Page> {
  final _formKey = GlobalKey<FormState>();

  static const _forestGreen = Color(0xFF1B5E20);
  static const _bgColor = Color(0xFFF3F6F3);
  static const _cardBorder = Color(0xFFD6E0D6);

  String get _draftKey => 'draft_form7_${widget.gridNumber}';
  String get _statusKey => 'status_form7_${widget.gridNumber}';

  // General & Location
  final _jobNoCtrl = TextEditingController();
  final _formCodeCtrl = TextEditingController(text: '09');
  final _mapsheetNoCtrl = TextEditingController();
  final _gridCodeCtrl = TextEditingController();
  final _latCtrl = TextEditingController();
  final _longCtrl = TextEditingController();

  // Sample & Proportion
  final _forestFloorSampleNoCtrl = TextEditingController();
  final _soilSampleNoCtrl = TextEditingController();
  final _gravelPropCtrl = TextEditingController();
  final _soilPropCtrl = TextEditingController();

  // Weights & Volume
  final _ffWeightP1Ctrl = TextEditingController();
  final _ffWeightP2Ctrl = TextEditingController();
  final _ffWeightP3Ctrl = TextEditingController();
  final _soilVolumeLabCtrl = TextEditingController();
  final _soilWeightCtrl = TextEditingController();

  // Checkboxes & Yes/No
  bool _soilPitP1 = false;
  bool _soilPitP2 = false;
  bool _soilPitP3 = false;
  String _composite200g = 'Yes';

  bool _ffCollectedP1 = false;
  bool _ffCollectedP2 = false;
  bool _ffCollectedP3 = false;
  String _bagsLabelled = 'Yes';

  // Sign-off
  final _dateCtrl = TextEditingController();
  final _crewLeaderCtrl = TextEditingController();

  List<String> _photoPaths = [];

  @override
  void initState() {
    super.initState();
    _gridCodeCtrl.text = widget.gridNumber;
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
        'jobNo': _jobNoCtrl.text,
        'formCode': _formCodeCtrl.text,
        'mapsheetNo': _mapsheetNoCtrl.text,
        'gridCode': _gridCodeCtrl.text,
        'lat': _latCtrl.text,
        'long': _longCtrl.text,
        'forestFloorSampleNo': _forestFloorSampleNoCtrl.text,
        'soilSampleNo': _soilSampleNoCtrl.text,
        'gravelProp': _gravelPropCtrl.text,
        'soilProp': _soilPropCtrl.text,
        'ffWeightP1': _ffWeightP1Ctrl.text,
        'ffWeightP2': _ffWeightP2Ctrl.text,
        'ffWeightP3': _ffWeightP3Ctrl.text,
        'soilVolumeLab': _soilVolumeLabCtrl.text,
        'soilWeight': _soilWeightCtrl.text,
        'soilPitP1': _soilPitP1,
        'soilPitP2': _soilPitP2,
        'soilPitP3': _soilPitP3,
        'composite200g': _composite200g,
        'ffCollectedP1': _ffCollectedP1,
        'ffCollectedP2': _ffCollectedP2,
        'ffCollectedP3': _ffCollectedP3,
        'bagsLabelled': _bagsLabelled,
        'date': _dateCtrl.text,
        'crewLeader': _crewLeaderCtrl.text,
        'photoPaths': _photoPaths,
      };

  Future<void> _loadDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_draftKey);
    if (raw == null) return;
    final data = jsonDecode(raw) as Map<String, dynamic>;
    setState(() {
      _jobNoCtrl.text = data['jobNo'] ?? '';
      _formCodeCtrl.text = data['formCode'] ?? '09';
      _mapsheetNoCtrl.text = data['mapsheetNo'] ?? '';
      _gridCodeCtrl.text = data['gridCode'] ?? widget.gridNumber;
      _latCtrl.text = data['lat'] ?? '';
      _longCtrl.text = data['long'] ?? '';
      _forestFloorSampleNoCtrl.text = data['forestFloorSampleNo'] ?? '';
      _soilSampleNoCtrl.text = data['soilSampleNo'] ?? '';
      _gravelPropCtrl.text = data['gravelProp'] ?? '';
      _soilPropCtrl.text = data['soilProp'] ?? '';
      _ffWeightP1Ctrl.text = data['ffWeightP1'] ?? '';
      _ffWeightP2Ctrl.text = data['ffWeightP2'] ?? '';
      _ffWeightP3Ctrl.text = data['ffWeightP3'] ?? '';
      _soilVolumeLabCtrl.text = data['soilVolumeLab'] ?? '';
      _soilWeightCtrl.text = data['soilWeight'] ?? '';
      _soilPitP1 = data['soilPitP1'] ?? false;
      _soilPitP2 = data['soilPitP2'] ?? false;
      _soilPitP3 = data['soilPitP3'] ?? false;
      _composite200g = data['composite200g'] ?? 'Yes';
      _ffCollectedP1 = data['ffCollectedP1'] ?? false;
      _ffCollectedP2 = data['ffCollectedP2'] ?? false;
      _ffCollectedP3 = data['ffCollectedP3'] ?? false;
      _bagsLabelled = data['bagsLabelled'] ?? 'Yes';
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
      const SnackBar(content: Text('Form 7 saved as draft.')),
    );
  }

  Future<void> _submitForm() async {
    final missing = <String>[];
    if (_gridCodeCtrl.text.trim().isEmpty) missing.add('Grid code');
    if (_crewLeaderCtrl.text.trim().isEmpty) missing.add('Crew Leader (name)');

    if (missing.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text('Please fill required (*) fields: ${missing.join(', ')}'),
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
      const SnackBar(content: Text('Form 7 submitted offline (Pending Sync)!')),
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
                if (type == TextInputType.number)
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
    String value,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _label(label),
            DropdownButtonFormField<String>(
              value: value,
              isExpanded: true,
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
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) => setState(() => onChanged(v)),
            ),
          ],
        ),
      );

  Widget _checkTile(String label, bool value, ValueChanged<bool> onChanged) =>
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        dense: true,
        activeColor: _forestGreen,
        title: Text(label, style: const TextStyle(fontSize: 13.5)),
        value: value,
        onChanged: (v) => setState(() => onChanged(v ?? false)),
      );

  @override
  void dispose() {
    for (final c in [
      _jobNoCtrl,
      _formCodeCtrl,
      _mapsheetNoCtrl,
      _gridCodeCtrl,
      _latCtrl,
      _longCtrl,
      _forestFloorSampleNoCtrl,
      _soilSampleNoCtrl,
      _gravelPropCtrl,
      _soilPropCtrl,
      _ffWeightP1Ctrl,
      _ffWeightP2Ctrl,
      _ffWeightP3Ctrl,
      _soilVolumeLabCtrl,
      _soilWeightCtrl,
      _dateCtrl,
      _crewLeaderCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        title: const Text('Form 7: Soil & Forest Floor'),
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
                    'NWPC 2023 • 3 plots of 1m × 1m at 20m from SP-1; Soil pits 30×30×30 cm',
                    style: TextStyle(fontSize: 12, color: Color(0xFF4B5E4B)),
                  ),
                ],
              ),
            ),

            _sectionCard('General & Location Details', [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _field('Job No. (1)', _jobNoCtrl,
                        hint: 'Enter job no.'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _field('Form code (2)', _formCodeCtrl, hint: '09'),
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _field('Mapsheet No. (3)', _mapsheetNoCtrl,
                        hint: 'Enter mapsheet'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _field('Grid code (4)', _gridCodeCtrl,
                        hint: 'Enter grid code', required: true),
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _field('Latitude (5)', _latCtrl,
                        hint: 'e.g., 17.752268', type: TextInputType.number),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _field('Longitude (6)', _longCtrl,
                        hint: 'e.g., 77.010197', type: TextInputType.number),
                  ),
                ],
              ),
            ]),

            _sectionCard('Samples & Proportions', [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _field('Forest floor sample No. (9)',
                        _forestFloorSampleNoCtrl,
                        hint: 'Sample no.'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _field('Soil sample No. (10)', _soilSampleNoCtrl,
                        hint: 'Sample no.'),
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _field('Proportion of gravel (7)', _gravelPropCtrl,
                        hint: '% or ratio', type: TextInputType.number),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _field('Proportion of soil (8)', _soilPropCtrl,
                        hint: '% or ratio', type: TextInputType.number),
                  ),
                ],
              ),
            ]),

            _sectionCard('Weights & Volume', [
              _field(
                'Weight of forest floor (g) - Plot 1 (360° North) (11)',
                _ffWeightP1Ctrl,
                hint: 'grams',
                type: TextInputType.number,
              ),
              _field(
                'Weight of forest floor (g) - Plot 2 (120° from SP-1) (12)',
                _ffWeightP2Ctrl,
                hint: 'grams',
                type: TextInputType.number,
              ),
              _field(
                'Weight of forest floor (g) - Plot 3 (240° from SP-1) (13)',
                _ffWeightP3Ctrl,
                hint: 'grams',
                type: TextInputType.number,
              ),
              _field(
                'Volume of soil (lab - not in field)',
                _soilVolumeLabCtrl,
                hint: 'Enter volume calculated in lab',
                type: TextInputType.number,
              ),
              _field(
                'Weight of soil (g) (14)',
                _soilWeightCtrl,
                hint: 'grams',
                type: TextInputType.number,
              ),
            ]),

            _sectionCard('Collection Checklist', [
              _label('Soil pits dug in:'),
              _checkTile('Plot 1', _soilPitP1, (v) => _soilPitP1 = v),
              _checkTile('Plot 2', _soilPitP2, (v) => _soilPitP2 = v),
              _checkTile('Plot 3', _soilPitP3, (v) => _soilPitP3 = v),
              const SizedBox(height: 8),
              _dropdown(
                'Composite 200 g soil sample collected',
                _composite200g,
                const ['Yes', 'No'],
                (v) => _composite200g = v ?? 'Yes',
              ),
              _label('Forest floor collected from:'),
              _checkTile('Plot 1', _ffCollectedP1, (v) => _ffCollectedP1 = v),
              _checkTile('Plot 2', _ffCollectedP2, (v) => _ffCollectedP2 = v),
              _checkTile('Plot 3', _ffCollectedP3, (v) => _ffCollectedP3 = v),
              const SizedBox(height: 8),
              _dropdown(
                'Bags labelled with sample card',
                _bagsLabelled,
                const ['Yes', 'No'],
                (v) => _bagsLabelled = v ?? 'Yes',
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