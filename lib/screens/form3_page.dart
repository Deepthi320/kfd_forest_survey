import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/photo_attachment_section.dart';

class _TreeEntry {
  _TreeEntry();

  final TextEditingController speciesName = TextEditingController();
  final TextEditingController sppCode = TextEditingController();
  final TextEditingController diaCm = TextEditingController();
  final TextEditingController causeOfDeath = TextEditingController();
  final TextEditingController cullPct = TextEditingController();
  final TextEditingController cw1 = TextEditingController();
  final TextEditingController cw2 = TextEditingController();
  final TextEditingController totalHt = TextEditingController();
  final TextEditingController uncompactedCrown = TextEditingController();
  final TextEditingController compactedCrown = TextEditingController();
  final TextEditingController dbtMm = TextEditingController();
  final TextEditingController barkVoidPct = TextEditingController();
  final TextEditingController clearBoleHt = TextEditingController();
  final TextEditingController dominance = TextEditingController();

  String status = 'A'; // A = Alive, D = Dead
  String? decayClass;
  String insect = 'N';
  String disease = 'N';

  Map<String, dynamic> toMap() => {
        'speciesName': speciesName.text,
        'sppCode': sppCode.text,
        'diaCm': diaCm.text,
        'status': status,
        'causeOfDeath': causeOfDeath.text,
        'cullPct': cullPct.text,
        'decayClass': decayClass,
        'cw1': cw1.text,
        'cw2': cw2.text,
        'totalHt': totalHt.text,
        'uncompactedCrown': uncompactedCrown.text,
        'compactedCrown': compactedCrown.text,
        'insect': insect,
        'disease': disease,
        'dbtMm': dbtMm.text,
        'barkVoidPct': barkVoidPct.text,
        'clearBoleHt': clearBoleHt.text,
        'dominance': dominance.text,
      };

  factory _TreeEntry.fromMap(Map<String, dynamic> map) {
    final t = _TreeEntry();
    t.speciesName.text = map['speciesName'] ?? '';
    t.sppCode.text = map['sppCode'] ?? '';
    t.diaCm.text = map['diaCm'] ?? '';
    t.status = map['status'] ?? 'A';
    t.causeOfDeath.text = map['causeOfDeath']?.toString() ?? '';
    t.cullPct.text = map['cullPct'] ?? '';
    t.decayClass = map['decayClass'];
    t.cw1.text = map['cw1'] ?? '';
    t.cw2.text = map['cw2'] ?? '';
    t.totalHt.text = map['totalHt'] ?? '';
    t.uncompactedCrown.text = map['uncompactedCrown'] ?? '';
    t.compactedCrown.text = map['compactedCrown'] ?? '';
    t.insect = map['insect'] ?? 'N';
    t.disease = map['disease'] ?? 'N';
    t.dbtMm.text = map['dbtMm'] ?? '';
    t.barkVoidPct.text = map['barkVoidPct'] ?? '';
    t.clearBoleHt.text = map['clearBoleHt'] ?? '';
    t.dominance.text = map['dominance']?.toString() ?? '';
    return t;
  }

  void dispose() {
    for (final c in [
      speciesName, sppCode, diaCm, causeOfDeath, cullPct, cw1, cw2, totalHt,
      uncompactedCrown, compactedCrown, dbtMm, barkVoidPct, clearBoleHt,
      dominance,
    ]) {
      c.dispose();
    }
  }
}

class Form3Page extends StatefulWidget {
  final String gridNumber;

  const Form3Page({super.key, required this.gridNumber});

  @override
  State<Form3Page> createState() => _Form3PageState();
}

class _Form3PageState extends State<Form3Page> {
  final _formKey = GlobalKey<FormState>();

  static const _forestGreen = Color(0xFF1B5E20);
  static const _bgColor = Color(0xFFF3F6F3);
  static const _cardBorder = Color(0xFFD6E0D6);

  String _subPlot = '1 Centre';
  bool _isStfSubPlot = false;
  String? _subPlotStatus;
  final _subPlotStatusOtherCtrl = TextEditingController();

  final _divisionCtrl = TextEditingController();
  final _rangeCtrl = TextEditingController();
  final _forestNameCtrl = TextEditingController();
  final _slopePctCtrl = TextEditingController();
  final _landUseCtrl = TextEditingController();
  final _totalBambooCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _crewLeaderCtrl = TextEditingController();

  final List<_TreeEntry> _trees = [_TreeEntry()];
  List<String> _photoPaths = [];

  String get _draftKey => 'draft_form3_${widget.gridNumber}_$_subPlot';
  String get _statusKey => 'status_form3_${widget.gridNumber}';

  static const _decayClassItems = [
    '1 - Sound',
    '2 - Slight decay',
    '3 - Moderate decay',
    '4 - Advanced decay',
  ];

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
        'slopePct': _slopePctCtrl.text,
        'landUse': _landUseCtrl.text,
        'totalBamboo': _totalBambooCtrl.text,
        'isStfSubPlot': _isStfSubPlot,
        'subPlotStatus': _subPlotStatus,
        'subPlotStatusOther': _subPlotStatusOtherCtrl.text,
        'date': _dateCtrl.text,
        'crewLeader': _crewLeaderCtrl.text,
        'trees': _trees.map((t) => t.toMap()).toList(),
        'photoPaths': _photoPaths,
      };

  Future<void> _loadDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_draftKey);

    for (final t in _trees) {
      t.dispose();
    }

    if (raw == null) {
      setState(() {
        _isStfSubPlot = _subPlot == '2 (360° N)';
        _subPlotStatus = null;
        _subPlotStatusOtherCtrl.clear();
        _slopePctCtrl.clear();
        _landUseCtrl.clear();
        _totalBambooCtrl.clear();
        _trees
          ..clear()
          ..add(_TreeEntry());
        _photoPaths = [];
      });
      return;
    }

    final data = jsonDecode(raw) as Map<String, dynamic>;
    final treeList = (data['trees'] as List<dynamic>? ?? [])
        .map((e) => _TreeEntry.fromMap(e as Map<String, dynamic>))
        .toList();

    setState(() {
      _divisionCtrl.text = data['division'] ?? '';
      _rangeCtrl.text = data['range'] ?? '';
      _forestNameCtrl.text = data['forestName'] ?? '';
      _slopePctCtrl.text = data['slopePct'] ?? '';
      _landUseCtrl.text = data['landUse'] ?? '';
      _totalBambooCtrl.text = data['totalBamboo'] ?? '';
      _isStfSubPlot = data['isStfSubPlot'] ?? (_subPlot == '2 (360° N)');
      _subPlotStatus = data['subPlotStatus'];
      _subPlotStatusOtherCtrl.text = data['subPlotStatusOther'] ?? '';
      if ((data['date'] ?? '').toString().isNotEmpty) {
        _dateCtrl.text = data['date'];
      }
      _crewLeaderCtrl.text = data['crewLeader'] ?? '';
      _trees
        ..clear()
        ..addAll(treeList.isEmpty ? [_TreeEntry()] : treeList);
      _photoPaths = List<String>.from(data['photoPaths'] ?? []);
    });
  }

  Future<void> _saveDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_draftKey, jsonEncode(_toMap()));
    await prefs.setString(_statusKey, 'Draft');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Form 3 ($_subPlot) saved as draft.')),
    );
  }

  Future<void> _submitForm() async {
    final missing = <String>[];
    if (_forestNameCtrl.text.trim().isEmpty) missing.add('Forest name');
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
      SnackBar(content: Text('Form 3 ($_subPlot) submitted offline (Pending Sync)!')),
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
            fontSize: 13,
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
    String hint = 'Select an option',
    bool required = false,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _label(label, required: required),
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

  Widget _buildTreeCard(int index) {
    final t = _trees[index];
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
                'Tree #${index + 1}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: _forestGreen,
                ),
              ),
              if (_trees.length > 1)
                IconButton(
                  onPressed: () {
                    setState(() {
                      t.dispose();
                      _trees.removeAt(index);
                    });
                  },
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  tooltip: 'Remove tree',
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
                child: _field('Species name', t.speciesName,
                    hint: 'e.g., Tectona grandis'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _field('Spp code', t.sppCode, hint: 'e.g., 012'),
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _field('Dia (cm)', t.diaCm,
                    hint: '≥ 10', type: TextInputType.number),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _dropdown(
                  'Status (A/D)',
                  t.status,
                  const ['A', 'D'],
                  (v) => t.status = v ?? 'A',
                ),
              ),
            ],
          ),
          if (t.status == 'D')
            _field(
              'Cause of death (if dead)',
              t.causeOfDeath,
              hint: 'Enter reason',
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _field('Rotten/missing cull %', t.cullPct,
                    hint: '0 - 100', type: TextInputType.number),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _dropdown(
                  'Decay class',
                  t.decayClass,
                  _decayClassItems,
                  (v) => t.decayClass = v,
                ),
              ),
            ],
          ),
          if (_isStfSubPlot) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Divider(height: 1, color: Color(0xFFD6E0D6)),
            ),
            const Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: Text(
                'Sample Tree Form (STF) Parameters',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: _forestGreen,
                  fontSize: 13.5,
                ),
              ),
            ),
            _subHeading('Crown width (m)'),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _field('CW1', t.cw1,
                      hint: 'm', type: TextInputType.number),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _field('CW2', t.cw2,
                      hint: 'm', type: TextInputType.number),
                ),
              ],
            ),
            _subHeading('Height (m)'),
            _field('Total', t.totalHt,
                hint: 'm', type: TextInputType.number),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _field('Uncompacted crown length', t.uncompactedCrown,
                      hint: 'm', type: TextInputType.number),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _field('Compacted crown length', t.compactedCrown,
                      hint: 'm', type: TextInputType.number),
                ),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _dropdown('Insect (Y/N)', t.insect, const ['Y', 'N'],
                      (v) => t.insect = v ?? 'N'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _dropdown('Disease (Y/N)', t.disease, const ['Y', 'N'],
                      (v) => t.disease = v ?? 'N'),
                ),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _field('DBT (mm)', t.dbtMm,
                      hint: 'mm', type: TextInputType.number),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _field('Bark void %', t.barkVoidPct,
                      hint: '0 - 100', type: TextInputType.number),
                ),
              ],
            ),
            _field('Clear bole ht (m)', t.clearBoleHt,
                hint: 'm', type: TextInputType.number),
            _field(
              'Dominance',
              t.dominance,
              hint: 'Enter dominance',
            ),
          ],
        ],
      ),
    );
  }

  @override
  void dispose() {
    for (final c in [
      _divisionCtrl, _rangeCtrl, _forestNameCtrl, _slopePctCtrl, _landUseCtrl,
      _totalBambooCtrl, _subPlotStatusOtherCtrl, _dateCtrl, _crewLeaderCtrl,
    ]) {
      c.dispose();
    }
    for (final t in _trees) {
      t.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        title: const Text('Form 3: Plot Enumeration & STF'),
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
                    'NWPC 2023 • Fields marked * are compulsory',
                    style: TextStyle(fontSize: 12, color: Color(0xFF4B5E4B)),
                  ),
                ],
              ),
            ),

            _sectionCard('Sub-plot Details', [
              _dropdown(
                'Sub-plot No.',
                _subPlot,
                const ['1 Centre', '2 (360° N)', '3 (120°)', '4 (240°)'],
                (v) {
                  if (v != null && v != _subPlot) {
                    _subPlot = v;
                    _loadDraft();
                  }
                },
              ),
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7FAF7),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _cardBorder),
                ),
                child: SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  activeColor: _forestGreen,
                  title: const Text(
                    'Selected for Sample Tree Form (STF)',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1F2933),
                    ),
                  ),
                  subtitle: const Text(
                    'Normally sub-plot 2 (North). Shows extra STF fields.',
                    style: TextStyle(fontSize: 12, color: Color(0xFF52606D)),
                  ),
                  value: _isStfSubPlot,
                  onChanged: (v) => setState(() => _isStfSubPlot = v),
                ),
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
                    child: _field('Slope %', _slopePctCtrl,
                        hint: 'e.g., 12', type: TextInputType.number),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _field('Land use class', _landUseCtrl,
                        hint: 'Enter class'),
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _field('Total bamboo clumps', _totalBambooCtrl,
                        hint: 'e.g., 5', type: TextInputType.number),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Total trees'),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE5EFE5),
                              borderRadius: BorderRadius.circular(10),
                              border:
                                  Border.all(color: const Color(0xFFB8CEB8)),
                            ),
                            child: Text(
                              '${_trees.length}',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: _forestGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              _dropdown(
                'Sub-plot status',
                _subPlotStatus,
                const [
                  'Laid out fully enumerated',
                  'Partly enumerated',
                  'Not laid out - inaccessible',
                  'Falls in water body / road / barren',
                  'Other',
                ],
                (v) => _subPlotStatus = v,
              ),
              if (_subPlotStatus == 'Other')
                _field('Specify sub-plot status', _subPlotStatusOtherCtrl,
                    hint: 'Describe sub-plot status'),
            ]),

            _sectionCard('Tree Enumeration (${_trees.length})', [
              for (int i = 0; i < _trees.length; i++) _buildTreeCard(i),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    setState(() => _trees.add(_TreeEntry()));
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Add Another Tree'),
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
                  Expanded(
                    child: _dateField('Date', _dateCtrl),
                  ),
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