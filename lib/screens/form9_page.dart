import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/photo_attachment_section.dart';

class _ClumpEntry {
  _ClumpEntry();

  final TextEditingController speciesName = TextEditingController();
  final TextEditingController code = TextEditingController();
  final TextEditingController subPlotNo = TextEditingController();
  final TextEditingController clumpSlNo = TextEditingController();
  final TextEditingController clumpDiaCm = TextEditingController();
  String sizeClass = 'S'; // S = Small, M = Medium, L = Large

  // Green Sound Culms
  final TextEditingController gsCur = TextEditingController(); // Current year
  final TextEditingController gs1to2_1 = TextEditingController(); // 1<2 cm
  final TextEditingController gs1to2_2 = TextEditingController(); // 2<5 cm
  final TextEditingController gs1to2_5 = TextEditingController(); // 5<8 cm
  final TextEditingController gs1to2_8 = TextEditingController(); // 8+ cm
  final TextEditingController gsOver2_1 = TextEditingController(); // 1<2 cm
  final TextEditingController gsOver2_2 = TextEditingController(); // 2<5 cm
  final TextEditingController gsOver2_5 = TextEditingController(); // 5<8 cm
  final TextEditingController gsOver2_8 = TextEditingController(); // 8+ cm

  // Green Damaged Culms
  final TextEditingController gdCur = TextEditingController(); // Current year
  final TextEditingController gd1to2_1 = TextEditingController(); // 1<2 cm
  final TextEditingController gd1to2_2 = TextEditingController(); // 2<5 cm
  final TextEditingController gd1to2_5 = TextEditingController(); // 5<8 cm
  final TextEditingController gd1to2_8 = TextEditingController(); // 8+ cm
  final TextEditingController gdOver2_1 = TextEditingController(); // 1<2 cm
  final TextEditingController gdOver2_2 = TextEditingController(); // 2<5 cm
  final TextEditingController gdOver2_5 = TextEditingController(); // 5<8 cm
  final TextEditingController gdOver2_8 = TextEditingController(); // 8+ cm

  // Dry Sound Culms
  final TextEditingController ds1 = TextEditingController();
  final TextEditingController ds2 = TextEditingController();
  final TextEditingController ds5 = TextEditingController();
  final TextEditingController ds8 = TextEditingController();

  // Dry Damaged Culms
  final TextEditingController dd1 = TextEditingController();
  final TextEditingController dd2 = TextEditingController();
  final TextEditingController dd5 = TextEditingController();
  final TextEditingController dd8 = TextEditingController();

  // Decayed & Manual Total
  final TextEditingController decayed = TextEditingController();
  final TextEditingController totalCulms = TextEditingController();

  List<TextEditingController> get _countCtrls => [
        gsCur, gs1to2_1, gs1to2_2, gs1to2_5, gs1to2_8,
        gsOver2_1, gsOver2_2, gsOver2_5, gsOver2_8,
        gdCur, gd1to2_1, gd1to2_2, gd1to2_5, gd1to2_8,
        gdOver2_1, gdOver2_2, gdOver2_5, gdOver2_8,
        ds1, ds2, ds5, ds8,
        dd1, dd2, dd5, dd8,
        decayed,
      ];

  Map<String, dynamic> toMap() => {
        'speciesName': speciesName.text,
        'code': code.text,
        'subPlotNo': subPlotNo.text,
        'clumpSlNo': clumpSlNo.text,
        'clumpDiaCm': clumpDiaCm.text,
        'sizeClass': sizeClass,
        'gsCur': gsCur.text,
        'gs1to2_1': gs1to2_1.text,
        'gs1to2_2': gs1to2_2.text,
        'gs1to2_5': gs1to2_5.text,
        'gs1to2_8': gs1to2_8.text,
        'gsOver2_1': gsOver2_1.text,
        'gsOver2_2': gsOver2_2.text,
        'gsOver2_5': gsOver2_5.text,
        'gsOver2_8': gsOver2_8.text,
        'gdCur': gdCur.text,
        'gd1to2_1': gd1to2_1.text,
        'gd1to2_2': gd1to2_2.text,
        'gd1to2_5': gd1to2_5.text,
        'gd1to2_8': gd1to2_8.text,
        'gdOver2_1': gdOver2_1.text,
        'gdOver2_2': gdOver2_2.text,
        'gdOver2_5': gdOver2_5.text,
        'gdOver2_8': gdOver2_8.text,
        'ds1': ds1.text,
        'ds2': ds2.text,
        'ds5': ds5.text,
        'ds8': ds8.text,
        'dd1': dd1.text,
        'dd2': dd2.text,
        'dd5': dd5.text,
        'dd8': dd8.text,
        'decayed': decayed.text,
        'totalCulms': totalCulms.text,
      };

  factory _ClumpEntry.fromMap(Map<String, dynamic> map) {
    final e = _ClumpEntry();
    e.speciesName.text = map['speciesName'] ?? '';
    e.code.text = map['code'] ?? '';
    e.subPlotNo.text = map['subPlotNo'] ?? '';
    e.clumpSlNo.text = map['clumpSlNo'] ?? '';
    e.clumpDiaCm.text = map['clumpDiaCm'] ?? '';
    e.sizeClass = map['sizeClass'] ?? 'S';
    e.gsCur.text = map['gsCur'] ?? '';
    e.gs1to2_1.text = map['gs1to2_1'] ?? '';
    e.gs1to2_2.text = map['gs1to2_2'] ?? '';
    e.gs1to2_5.text = map['gs1to2_5'] ?? '';
    e.gs1to2_8.text = map['gs1to2_8'] ?? '';
    e.gsOver2_1.text = map['gsOver2_1'] ?? '';
    e.gsOver2_2.text = map['gsOver2_2'] ?? '';
    e.gsOver2_5.text = map['gsOver2_5'] ?? '';
    e.gsOver2_8.text = map['gsOver2_8'] ?? '';
    e.gdCur.text = map['gdCur'] ?? '';
    e.gd1to2_1.text = map['gd1to2_1'] ?? '';
    e.gd1to2_2.text = map['gd1to2_2'] ?? '';
    e.gd1to2_5.text = map['gd1to2_5'] ?? '';
    e.gd1to2_8.text = map['gd1to2_8'] ?? '';
    e.gdOver2_1.text = map['gdOver2_1'] ?? '';
    e.gdOver2_2.text = map['gdOver2_2'] ?? '';
    e.gdOver2_5.text = map['gdOver2_5'] ?? '';
    e.gdOver2_8.text = map['gdOver2_8'] ?? '';
    e.ds1.text = map['ds1'] ?? '';
    e.ds2.text = map['ds2'] ?? '';
    e.ds5.text = map['ds5'] ?? '';
    e.ds8.text = map['ds8'] ?? '';
    e.dd1.text = map['dd1'] ?? '';
    e.dd2.text = map['dd2'] ?? '';
    e.dd5.text = map['dd5'] ?? '';
    e.dd8.text = map['dd8'] ?? '';
    e.decayed.text = map['decayed'] ?? '';
    e.totalCulms.text = map['totalCulms'] ?? '';
    return e;
  }

  void dispose() {
    speciesName.dispose();
    code.dispose();
    subPlotNo.dispose();
    clumpSlNo.dispose();
    clumpDiaCm.dispose();
    totalCulms.dispose();
    for (final c in _countCtrls) {
      c.dispose();
    }
  }
}

class Form9Page extends StatefulWidget {
  final String gridNumber;

  const Form9Page({super.key, required this.gridNumber});

  @override
  State<Form9Page> createState() => _Form9PageState();
}

class _Form9PageState extends State<Form9Page> {
  final _formKey = GlobalKey<FormState>();

  static const _forestGreen = Color(0xFF1B5E20);
  static const _bgColor = Color(0xFFF3F6F3);
  static const _cardBorder = Color(0xFFD6E0D6);

  String get _draftKey => 'draft_form9_${widget.gridNumber}';
  String get _statusKey => 'status_form9_${widget.gridNumber}';

  final _jobNoCtrl = TextEditingController();
  final _formCodeCtrl = TextEditingController();
  final _mapsheetNoCtrl = TextEditingController();
  final _gridCodeCtrl = TextEditingController();
  final _avgHt1cmCtrl = TextEditingController();
  final _avgHt2cmCtrl = TextEditingController();
  final _divisionRangeCtrl = TextEditingController();
  String? _bambooQuality;
  final _dateCtrl = TextEditingController();
  final _crewLeaderCtrl = TextEditingController();

  final List<_ClumpEntry> _entries = [_ClumpEntry()];
  List<String> _photoPaths = [];

  static const _qualityItems = [
    'Site I (≥9 m)',
    'Site II (6-9 m)',
    'Site III (2-6 m)',
    'Regeneration crop',
    'Not applicable',
  ];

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
        'avgHt1cm': _avgHt1cmCtrl.text,
        'avgHt2cm': _avgHt2cmCtrl.text,
        'divisionRange': _divisionRangeCtrl.text,
        'bambooQuality': _bambooQuality,
        'date': _dateCtrl.text,
        'crewLeader': _crewLeaderCtrl.text,
        'entries': _entries.map((e) => e.toMap()).toList(),
        'photoPaths': _photoPaths,
      };

  Future<void> _loadDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_draftKey);
    if (raw == null) return;

    final data = jsonDecode(raw) as Map<String, dynamic>;
    final list = (data['entries'] as List<dynamic>? ?? [])
        .map((e) => _ClumpEntry.fromMap(e as Map<String, dynamic>))
        .toList();

    for (final e in _entries) {
      e.dispose();
    }

    setState(() {
      _jobNoCtrl.text = data['jobNo'] ?? '';
      _formCodeCtrl.text = data['formCode'] ?? '';
      _mapsheetNoCtrl.text = data['mapsheetNo'] ?? '';
      _gridCodeCtrl.text = data['gridCode'] ?? widget.gridNumber;
      _avgHt1cmCtrl.text = data['avgHt1cm'] ?? '';
      _avgHt2cmCtrl.text = data['avgHt2cm'] ?? '';
      _divisionRangeCtrl.text = data['divisionRange'] ?? '';
      _bambooQuality = data['bambooQuality'];
      if ((data['date'] ?? '').toString().isNotEmpty) {
        _dateCtrl.text = data['date'];
      }
      _crewLeaderCtrl.text = data['crewLeader'] ?? '';
      _entries
        ..clear()
        ..addAll(list.isEmpty ? [_ClumpEntry()] : list);
      _photoPaths = List<String>.from(data['photoPaths'] ?? []);
    });
  }

  Future<void> _saveDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_draftKey, jsonEncode(_toMap()));
    await prefs.setString(_statusKey, 'Draft');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Form 9 saved as draft.')),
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
      const SnackBar(content: Text('Form 9 submitted offline (Pending Sync)!')),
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
        padding: const EdgeInsets.only(top: 6, bottom: 6),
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
    bool digitsOnly = false,
    String? hint,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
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
                    const TextStyle(color: Color(0xFF7B8794), fontSize: 13.5),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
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
    String hint = 'Select an option',
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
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
                  horizontal: 10,
                  vertical: 10,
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

  Widget _numRow4(
    String l1, TextEditingController c1,
    String l2, TextEditingController c2,
    String l3, TextEditingController c3,
    String l4, TextEditingController c4,
  ) =>
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _field(l1, c1,
                hint: '0', type: TextInputType.number, digitsOnly: true),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _field(l2, c2,
                hint: '0', type: TextInputType.number, digitsOnly: true),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _field(l3, c3,
                hint: '0', type: TextInputType.number, digitsOnly: true),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _field(l4, c4,
                hint: '0', type: TextInputType.number, digitsOnly: true),
          ),
        ],
      );

  Widget _buildClumpCard(int index) {
    final e = _entries[index];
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
                'Clump #${index + 1}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: _forestGreen,
                ),
              ),
              if (_entries.length > 1)
                IconButton(
                  onPressed: () {
                    setState(() {
                      e.dispose();
                      _entries.removeAt(index);
                    });
                  },
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: _field('Species name', e.speciesName,
                    hint: 'Botanical / local'),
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
                child: _field('Sub-plot No.', e.subPlotNo,
                    hint: 'e.g., 2',
                    type: TextInputType.number,
                    digitsOnly: true),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _field('Clump Sl. No.', e.clumpSlNo,
                    hint: 'e.g., 03',
                    type: TextInputType.number,
                    digitsOnly: true),
              ),
            ],
          ),
          _field('Clump dia (cm)', e.clumpDiaCm,
              hint: 'cm', type: TextInputType.number),
          _dropdown(
            'Clump size class (S <1m, M 1-2m, L ≥2m)',
            e.sizeClass,
            const ['S', 'M', 'L'],
            (v) => e.sizeClass = v ?? 'S',
          ),
          _subHeading('Green Sound Culms'),
          _field('Current year', e.gsCur,
              hint: '0', type: TextInputType.number, digitsOnly: true),
          _subHeading('One to two years old (cm)'),
          _numRow4(
              '1<2', e.gs1to2_1, '2<5', e.gs1to2_2, '5<8', e.gs1to2_5, '8+', e.gs1to2_8),
          _subHeading('Over two years old (cm)'),
          _numRow4(
              '1<2', e.gsOver2_1, '2<5', e.gsOver2_2, '5<8', e.gsOver2_5, '8+', e.gsOver2_8),
          _subHeading('Green Damaged Culms'),
          _field('Current year', e.gdCur,
              hint: '0', type: TextInputType.number, digitsOnly: true),
          _subHeading('One to two years old (cm)'),
          _numRow4(
              '1<2', e.gd1to2_1, '2<5', e.gd1to2_2, '5<8', e.gd1to2_5, '8+', e.gd1to2_8),
          _subHeading('Over two years old (cm)'),
          _numRow4(
              '1<2', e.gdOver2_1, '2<5', e.gdOver2_2, '5<8', e.gdOver2_5, '8+', e.gdOver2_8),
          _subHeading('Dry Sound Culms (cm)'),
          _numRow4('1<2', e.ds1, '2<5', e.ds2, '5<8', e.ds5, '8+', e.ds8),
          _subHeading('Dry Damaged Culms (cm)'),
          _numRow4('1<2', e.dd1, '2<5', e.dd2, '5<8', e.dd5, '8+', e.dd8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _field('Decayed culms', e.decayed,
                    hint: '0', type: TextInputType.number, digitsOnly: true),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _field('Total no. of culms', e.totalCulms,
                    hint: 'Enter total',
                    type: TextInputType.number,
                    digitsOnly: true),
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
      _jobNoCtrl, _formCodeCtrl, _mapsheetNoCtrl, _gridCodeCtrl,
      _avgHt1cmCtrl, _avgHt2cmCtrl, _divisionRangeCtrl,
      _dateCtrl, _crewLeaderCtrl,
    ]) {
      c.dispose();
    }
    for (final e in _entries) {
      e.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        title: const Text('Form 9: Bamboo Clump Analysis'),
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
                    'NWPC 2023 • Count culms of selected clumps by age, condition & diameter',
                    style: TextStyle(fontSize: 12, color: Color(0xFF4B5E4B)),
                  ),
                ],
              ),
            ),

            _sectionCard('General & Quality Details', [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _field('Job No. (1)', _jobNoCtrl,
                        hint: 'Enter job no.'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _field('Form code (2)', _formCodeCtrl,
                        hint: 'Form code'),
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
                    child: _field(
                      'Avg. culm ht (dcm) up to 1 cm top dia (38)',
                      _avgHt1cmCtrl,
                      hint: 'dcm',
                      type: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _field(
                      'Avg. culm ht (dcm) up to 2 cm top dia (39)',
                      _avgHt2cmCtrl,
                      hint: 'dcm',
                      type: TextInputType.number,
                    ),
                  ),
                ],
              ),
              _field('Division / Range', _divisionRangeCtrl,
                  hint: 'Enter division / range'),
              _dropdown(
                'Bamboo quality (40)',
                _bambooQuality,
                _qualityItems,
                (v) => _bambooQuality = v,
              ),
            ]),

            _sectionCard('Clump Analysis (${_entries.length})', [
              for (int i = 0; i < _entries.length; i++) _buildClumpCard(i),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => setState(() => _entries.add(_ClumpEntry())),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Clump Entry'),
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