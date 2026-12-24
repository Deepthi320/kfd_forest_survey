import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/photo_attachment_section.dart';

class _BiomassWoodyEntry {
  _BiomassWoodyEntry();

  final TextEditingController speciesName = TextEditingController();
  final TextEditingController woodyGreenWt = TextEditingController();
  final TextEditingController woodyDryPct = TextEditingController();
  final TextEditingController nonWoodyGreenWt = TextEditingController();
  final TextEditingController nonWoodyDryPct = TextEditingController();

  Map<String, dynamic> toMap() => {
        'speciesName': speciesName.text,
        'woodyGreenWt': woodyGreenWt.text,
        'woodyDryPct': woodyDryPct.text,
        'nonWoodyGreenWt': nonWoodyGreenWt.text,
        'nonWoodyDryPct': nonWoodyDryPct.text,
      };

  factory _BiomassWoodyEntry.fromMap(Map<String, dynamic> map) {
    final e = _BiomassWoodyEntry();
    e.speciesName.text = map['speciesName'] ?? '';
    e.woodyGreenWt.text = map['woodyGreenWt'] ?? '';
    e.woodyDryPct.text = map['woodyDryPct'] ?? '';
    e.nonWoodyGreenWt.text = map['nonWoodyGreenWt'] ?? '';
    e.nonWoodyDryPct.text = map['nonWoodyDryPct'] ?? '';
    return e;
  }

  void dispose() {
    for (final c in [
      speciesName,
      woodyGreenWt,
      woodyDryPct,
      nonWoodyGreenWt,
      nonWoodyDryPct,
    ]) {
      c.dispose();
    }
  }
}

class _BiomassHerbEntry {
  _BiomassHerbEntry();

  final TextEditingController speciesName = TextEditingController();
  final TextEditingController greenWtG = TextEditingController();
  final TextEditingController dryPct = TextEditingController();

  Map<String, dynamic> toMap() => {
        'speciesName': speciesName.text,
        'greenWtG': greenWtG.text,
        'dryPct': dryPct.text,
      };

  factory _BiomassHerbEntry.fromMap(Map<String, dynamic> map) {
    final e = _BiomassHerbEntry();
    e.speciesName.text = map['speciesName'] ?? '';
    e.greenWtG.text = map['greenWtG'] ?? '';
    e.dryPct.text = map['dryPct'] ?? '';
    return e;
  }

  void dispose() {
    for (final c in [speciesName, greenWtG, dryPct]) {
      c.dispose();
    }
  }
}

class Form5Page extends StatefulWidget {
  final String gridNumber;

  const Form5Page({super.key, required this.gridNumber});

  @override
  State<Form5Page> createState() => _Form5PageState();
}

class _Form5PageState extends State<Form5Page> {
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
  final _remarksCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _crewLeaderCtrl = TextEditingController();

  final List<_BiomassWoodyEntry> _shrubsList = [_BiomassWoodyEntry()];
  final List<_BiomassWoodyEntry> _climbersList = [_BiomassWoodyEntry()];
  final List<_BiomassHerbEntry> _herbsList = [_BiomassHerbEntry()];
  List<String> _photoPaths = [];

  String get _draftKey => 'draft_form5_${widget.gridNumber}_$_subPlot';
  String get _statusKey => 'status_form5_${widget.gridNumber}';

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
        'remarks': _remarksCtrl.text,
        'date': _dateCtrl.text,
        'crewLeader': _crewLeaderCtrl.text,
        'shrubs': _shrubsList.map((e) => e.toMap()).toList(),
        'climbers': _climbersList.map((e) => e.toMap()).toList(),
        'herbs': _herbsList.map((e) => e.toMap()).toList(),
        'photoPaths': _photoPaths,
      };

  Future<void> _loadDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_draftKey);

    for (final e in _shrubsList) {
      e.dispose();
    }
    for (final e in _climbersList) {
      e.dispose();
    }
    for (final e in _herbsList) {
      e.dispose();
    }

    if (raw == null) {
      setState(() {
        _remarksCtrl.clear();
        _shrubsList
          ..clear()
          ..add(_BiomassWoodyEntry());
        _climbersList
          ..clear()
          ..add(_BiomassWoodyEntry());
        _herbsList
          ..clear()
          ..add(_BiomassHerbEntry());
        _photoPaths = [];
      });
      return;
    }

    final data = jsonDecode(raw) as Map<String, dynamic>;
    final shrubs = (data['shrubs'] as List<dynamic>? ?? [])
        .map((e) => _BiomassWoodyEntry.fromMap(e as Map<String, dynamic>))
        .toList();
    final climbers = (data['climbers'] as List<dynamic>? ?? [])
        .map((e) => _BiomassWoodyEntry.fromMap(e as Map<String, dynamic>))
        .toList();
    final herbs = (data['herbs'] as List<dynamic>? ?? [])
        .map((e) => _BiomassHerbEntry.fromMap(e as Map<String, dynamic>))
        .toList();

    setState(() {
      _divisionCtrl.text = data['division'] ?? '';
      _rangeCtrl.text = data['range'] ?? '';
      _forestNameCtrl.text = data['forestName'] ?? '';
      _latCtrl.text = data['lat'] ?? '';
      _longCtrl.text = data['long'] ?? '';
      _remarksCtrl.text = data['remarks'] ?? '';
      if ((data['date'] ?? '').toString().isNotEmpty) {
        _dateCtrl.text = data['date'];
      }
      _crewLeaderCtrl.text = data['crewLeader'] ?? '';
      _shrubsList
        ..clear()
        ..addAll(shrubs.isEmpty ? [_BiomassWoodyEntry()] : shrubs);
      _climbersList
        ..clear()
        ..addAll(climbers.isEmpty ? [_BiomassWoodyEntry()] : climbers);
      _herbsList
        ..clear()
        ..addAll(herbs.isEmpty ? [_BiomassHerbEntry()] : herbs);
      _photoPaths = List<String>.from(data['photoPaths'] ?? []);
    });
  }

  Future<void> _saveDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_draftKey, jsonEncode(_toMap()));
    await prefs.setString(_statusKey, 'Draft');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Form 5 (Sub-plot $_subPlot) saved as draft.')),
    );
  }

  Future<void> _submitForm() async {
    final missing = <String>[];
    if (_forestNameCtrl.text.trim().isEmpty) missing.add('Forest name');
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
      SnackBar(
        content: Text(
          'Form 5 (Sub-plot $_subPlot) submitted offline (Pending Sync)!',
        ),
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

  Widget _subHeading(String text) => Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 8),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: _forestGreen,
          ),
        ),
      );

  Widget _field(
    String label,
    TextEditingController ctrl, {
    TextInputType type = TextInputType.text,
    bool required = false,
    int maxLines = 1,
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
              maxLines: maxLines,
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

  Widget _buildWoodyCard(
    String title,
    List<_BiomassWoodyEntry> list,
    int index,
  ) {
    final e = list[index];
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
                '$title #${index + 1}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: _forestGreen,
                ),
              ),
              if (list.length > 1)
                IconButton(
                  onPressed: () {
                    setState(() {
                      e.dispose();
                      list.removeAt(index);
                    });
                  },
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          const SizedBox(height: 8),
          _field('Species name', e.speciesName, hint: 'Botanical / local'),
          _subHeading('Woody part'),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _field('Green wt (kg, 2 dec.)', e.woodyGreenWt,
                    hint: 'e.g., 1.25', type: TextInputType.number),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _field('Dry wt (%)', e.woodyDryPct,
                    hint: 'Lab %', type: TextInputType.number),
              ),
            ],
          ),
          _subHeading('Non-woody part'),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _field('Green wt (kg, 2 dec.)', e.nonWoodyGreenWt,
                    hint: 'e.g., 0.85', type: TextInputType.number),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _field('Dry wt (%)', e.nonWoodyDryPct,
                    hint: 'Lab %', type: TextInputType.number),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHerbCard(int index) {
    final e = _herbsList[index];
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
                'Herb #${index + 1}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: _forestGreen,
                ),
              ),
              if (_herbsList.length > 1)
                IconButton(
                  onPressed: () {
                    setState(() {
                      e.dispose();
                      _herbsList.removeAt(index);
                    });
                  },
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          const SizedBox(height: 8),
          _field('Species name', e.speciesName, hint: 'Botanical / local'),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _field('Green wt (g)', e.greenWtG,
                    hint: 'grams', type: TextInputType.number),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _field('Dry wt (%)', e.dryPct,
                    hint: 'Lab %', type: TextInputType.number),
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
      _forestNameCtrl,
      _latCtrl,
      _longCtrl,
      _remarksCtrl,
      _dateCtrl,
      _crewLeaderCtrl,
    ]) {
      c.dispose();
    }
    for (final e in _shrubsList) {
      e.dispose();
    }
    for (final e in _climbersList) {
      e.dispose();
    }
    for (final e in _herbsList) {
      e.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        title: const Text('Form 5: Biomass'),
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
                    'NWPC 2023 • Micro-plots 5 m East (90°): Shrubs/Climbers 1.7 m, Herbs 0.6 m',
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
              _field('Forest name', _forestNameCtrl,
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

            _sectionCard('Shrubs (${_shrubsList.length})', [
              for (int i = 0; i < _shrubsList.length; i++)
                _buildWoodyCard('Shrub', _shrubsList, i),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () =>
                      setState(() => _shrubsList.add(_BiomassWoodyEntry())),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Shrub Species'),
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

            _sectionCard('Climbers (${_climbersList.length})', [
              for (int i = 0; i < _climbersList.length; i++)
                _buildWoodyCard('Climber', _climbersList, i),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () =>
                      setState(() => _climbersList.add(_BiomassWoodyEntry())),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Climber Species'),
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

            _sectionCard('Herbs (${_herbsList.length})', [
              for (int i = 0; i < _herbsList.length; i++) _buildHerbCard(i),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () =>
                      setState(() => _herbsList.add(_BiomassHerbEntry())),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Herb Species'),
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

            _sectionCard('Remarks', [
              _field(
                'Remarks',
                _remarksCtrl,
                hint: 'Enter any field observations or notes',
                maxLines: 3,
              ),
            ]),

            _sectionCard('Sign-off', [
              _dateField('Date', _dateCtrl),
              _field('Crew Leader (name)', _crewLeaderCtrl,
                  hint: 'Enter crew leader name', required: true),
              const Text(
                'Note: Dry wt (%) is worked out after oven drying of the sub-sample in the office / lab.',
                style: TextStyle(fontSize: 12, color: Color(0xFF52606D)),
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