import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/photo_attachment_section.dart';

class _RefTreeEntry {
  final TextEditingController sppCode = TextEditingController();
  final TextEditingController speciesName = TextEditingController();
  final TextEditingController distM = TextEditingController();
  final TextEditingController bearing = TextEditingController();

  Map<String, String> toMap() => {
        'sppCode': sppCode.text,
        'speciesName': speciesName.text,
        'distM': distM.text,
        'bearing': bearing.text,
      };

  void loadMap(Map<String, dynamic> map) {
    sppCode.text = map['sppCode'] ?? '';
    speciesName.text = map['speciesName'] ?? '';
    distM.text = map['distM'] ?? '';
    bearing.text = map['bearing'] ?? '';
  }

  void dispose() {
    sppCode.dispose();
    speciesName.dispose();
    distM.dispose();
    bearing.dispose();
  }
}

class Form1PlotApproachPage extends StatefulWidget {
  final String gridNumber;

  const Form1PlotApproachPage({super.key, required this.gridNumber});

  @override
  State<Form1PlotApproachPage> createState() => _Form1PlotApproachPageState();
}

class _Form1PlotApproachPageState extends State<Form1PlotApproachPage> {
  final _formKey = GlobalKey<FormState>();

  static const _forestGreen = Color(0xFF1B5E20);
  static const _bgColor = Color(0xFFF3F6F3);
  static const _cardBorder = Color(0xFFD6E0D6);

  String get _draftKey => 'draft_form1_${widget.gridNumber}';
  String get _statusKey => 'status_form1_${widget.gridNumber}';

  // Basic Details
  final _forestNameCtrl = TextEditingController();
  final _campNameCtrl = TextEditingController();

  // A. Journey by Vehicle
  final _vehStartTimeCtrl = TextEditingController();
  final _vehDistCtrl = TextEditingController();
  final _vehTimeTakenCtrl = TextEditingController();
  final _vehLatCtrl = TextEditingController();
  final _vehLongCtrl = TextEditingController();
  String? _vehicleUsed;
  final _vehicleOtherCtrl = TextEditingController();

  // B. Journey on Foot
  final _footStartTimeCtrl = TextEditingController();
  final _footDistCtrl = TextEditingController();
  final _plotArrivalCtrl = TextEditingController();
  final _plotDepartureCtrl = TextEditingController();
  final _campReturnCtrl = TextEditingController();
  String _plotStatus = 'Visited - plot laid out, all data collected';
  final _plotStatusOtherCtrl = TextEditingController();

  // C. Crew
  final _crewNavCtrl = TextEditingController();
  final _crewLayoutCtrl = TextEditingController();
  final _crewTreeEnumCtrl = TextEditingController();
  final _crewHeightCtrl = TextEditingController();
  final _crewBarkCtrl = TextEditingController();
  final _crewBambooEnumCtrl = TextEditingController();
  final _crewBambooWtCtrl = TextEditingController();
  final _crewHerbsCtrl = TextEditingController();
  final _crewSoilCtrl = TextEditingController();

  // D. Reference Trees
  final List<_RefTreeEntry> _refTrees = [
    _RefTreeEntry(),
    _RefTreeEntry(),
    _RefTreeEntry(),
  ];

  // E. If Plot Not Laid Out
  final _notLaidLatCtrl = TextEditingController();
  final _notLaidLongCtrl = TextEditingController();
  String? _notLaidReason;
  final _notLaidReasonOtherCtrl = TextEditingController();

  // F. Crew Leader & Remarks
  final _crewLeaderCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();

  List<String> _photoPaths = [];

  static const _vehicleOptions = [
    'Jeep/4x4',
    'Boat',
    'Two-wheeler',
    'Bus',
    'None (on foot from camp)',
    'Other',
  ];

  static const _plotStatusOptions = [
    'Visited - plot laid out, all data collected',
    'Visited & described, not laid out (steep slope / obstruction)',
    'Not approached - vicinity visited & described',
    'Not seen/inaccessible',
    'Other',
  ];

  static const _notLaidReasonOptions = [
    'Steep slope/cliff',
    'Wild animal risk',
    'River / water body',
    'Dense thicket',
    'Other',
  ];

  bool get _isPlotLaidOut =>
      _plotStatus == 'Visited - plot laid out, all data collected';

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _dateCtrl.text =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
    _loadDraft();
  }

  Map<String, dynamic> _toMap() => {
        'forestName': _forestNameCtrl.text,
        'campName': _campNameCtrl.text,
        'vehStartTime': _vehStartTimeCtrl.text,
        'vehDist': _vehDistCtrl.text,
        'vehTimeTaken': _vehTimeTakenCtrl.text,
        'vehLat': _vehLatCtrl.text,
        'vehLong': _vehLongCtrl.text,
        'vehicleUsed': _vehicleUsed,
        'vehicleOther': _vehicleOtherCtrl.text,
        'footStartTime': _footStartTimeCtrl.text,
        'footDist': _footDistCtrl.text,
        'plotArrival': _plotArrivalCtrl.text,
        'plotDeparture': _plotDepartureCtrl.text,
        'campReturn': _campReturnCtrl.text,
        'plotStatus': _plotStatus,
        'plotStatusOther': _plotStatusOtherCtrl.text,
        'crewNav': _crewNavCtrl.text,
        'crewLayout': _crewLayoutCtrl.text,
        'crewTreeEnum': _crewTreeEnumCtrl.text,
        'crewHeight': _crewHeightCtrl.text,
        'crewBark': _crewBarkCtrl.text,
        'crewBambooEnum': _crewBambooEnumCtrl.text,
        'crewBambooWt': _crewBambooWtCtrl.text,
        'crewHerbs': _crewHerbsCtrl.text,
        'crewSoil': _crewSoilCtrl.text,
        'refTrees': _refTrees.map((e) => e.toMap()).toList(),
        'notLaidLat': _notLaidLatCtrl.text,
        'notLaidLong': _notLaidLongCtrl.text,
        'notLaidReason': _notLaidReason,
        'notLaidReasonOther': _notLaidReasonOtherCtrl.text,
        'crewLeader': _crewLeaderCtrl.text,
        'remarks': _remarksCtrl.text,
        'date': _dateCtrl.text,
        'photoPaths': _photoPaths,
      };

  Future<void> _loadDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_draftKey);
    if (raw == null) return;
    final data = jsonDecode(raw) as Map<String, dynamic>;
    setState(() {
      _forestNameCtrl.text = data['forestName'] ?? '';
      _campNameCtrl.text = data['campName'] ?? '';
      _vehStartTimeCtrl.text = data['vehStartTime'] ?? '';
      _vehDistCtrl.text = data['vehDist'] ?? '';
      _vehTimeTakenCtrl.text = data['vehTimeTaken'] ?? '';
      _vehLatCtrl.text = data['vehLat'] ?? '';
      _vehLongCtrl.text = data['vehLong'] ?? '';
      _vehicleUsed = data['vehicleUsed'];
      _vehicleOtherCtrl.text = data['vehicleOther'] ?? '';
      _footStartTimeCtrl.text = data['footStartTime'] ?? '';
      _footDistCtrl.text = data['footDist'] ?? '';
      _plotArrivalCtrl.text = data['plotArrival'] ?? '';
      _plotDepartureCtrl.text = data['plotDeparture'] ?? '';
      _campReturnCtrl.text = data['campReturn'] ?? '';
      _plotStatus = data['plotStatus'] ?? _plotStatusOptions.first;
      _plotStatusOtherCtrl.text = data['plotStatusOther'] ?? '';
      _crewNavCtrl.text = data['crewNav'] ?? '';
      _crewLayoutCtrl.text = data['crewLayout'] ?? '';
      _crewTreeEnumCtrl.text = data['crewTreeEnum'] ?? '';
      _crewHeightCtrl.text = data['crewHeight'] ?? '';
      _crewBarkCtrl.text = data['crewBark'] ?? '';
      _crewBambooEnumCtrl.text = data['crewBambooEnum'] ?? '';
      _crewBambooWtCtrl.text = data['crewBambooWt'] ?? '';
      _crewHerbsCtrl.text = data['crewHerbs'] ?? '';
      _crewSoilCtrl.text = data['crewSoil'] ?? '';

      final savedTrees = data['refTrees'] as List<dynamic>? ?? [];
      for (int i = 0; i < _refTrees.length && i < savedTrees.length; i++) {
        _refTrees[i].loadMap(savedTrees[i] as Map<String, dynamic>);
      }

      _notLaidLatCtrl.text = data['notLaidLat'] ?? '';
      _notLaidLongCtrl.text = data['notLaidLong'] ?? '';
      _notLaidReason = data['notLaidReason'];
      _notLaidReasonOtherCtrl.text = data['notLaidReasonOther'] ?? '';
      _crewLeaderCtrl.text = data['crewLeader'] ?? '';
      _remarksCtrl.text = data['remarks'] ?? '';
      if ((data['date'] ?? '').toString().isNotEmpty) {
        _dateCtrl.text = data['date'];
      }
      _photoPaths = List<String>.from(data['photoPaths'] ?? []);
    });
  }

  Future<void> _pickTime(TextEditingController ctrl) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      final hh = picked.hour.toString().padLeft(2, '0');
      final mm = picked.minute.toString().padLeft(2, '0');
      setState(() {
        ctrl.text = '$hh:$mm hrs';
      });
    }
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

  Future<void> _saveDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_draftKey, jsonEncode(_toMap()));
    await prefs.setString(_statusKey, 'Draft');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Form 1 saved as draft.')),
    );
  }

  Future<void> _submitForm() async {
    final missing = <String>[];
    if (_forestNameCtrl.text.trim().isEmpty) missing.add('Forest Name');
    if (_campNameCtrl.text.trim().isEmpty) missing.add('Name of Camp');
    if (_crewLeaderCtrl.text.trim().isEmpty) missing.add('Name of the Crew Leader');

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
      const SnackBar(content: Text('Form 1 submitted offline (Pending Sync)!')),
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
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(color: Color(0xFF7B8794), fontSize: 14),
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

  Widget _timeField(
    String label,
    TextEditingController ctrl, {
    bool required = false,
    String hint = 'Tap to select time',
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _label(label, required: required),
            TextFormField(
              controller: ctrl,
              readOnly: true,
              onTap: () => _pickTime(ctrl),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(color: Color(0xFF7B8794), fontSize: 14),
                suffixIcon: const Icon(
                  Icons.access_time_rounded,
                  color: _forestGreen,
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
                hintText: 'Tap to select date',
                hintStyle: const TextStyle(color: Color(0xFF7B8794), fontSize: 14),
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

  @override
  void dispose() {
    for (final c in [
      _forestNameCtrl, _campNameCtrl, _vehStartTimeCtrl, _vehDistCtrl,
      _vehTimeTakenCtrl, _vehLatCtrl, _vehLongCtrl, _vehicleOtherCtrl,
      _footStartTimeCtrl, _footDistCtrl, _plotArrivalCtrl, _plotDepartureCtrl,
      _campReturnCtrl, _plotStatusOtherCtrl, _crewNavCtrl, _crewLayoutCtrl,
      _crewTreeEnumCtrl, _crewHeightCtrl, _crewBarkCtrl, _crewBambooEnumCtrl,
      _crewBambooWtCtrl, _crewHerbsCtrl, _crewSoilCtrl, _notLaidLatCtrl,
      _notLaidLongCtrl, _notLaidReasonOtherCtrl, _crewLeaderCtrl, _remarksCtrl,
      _dateCtrl,
    ]) {
      c.dispose();
    }
    for (final t in _refTrees) {
      t.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        title: const Text('Form 1: Plot Approach'),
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

            _sectionCard('Basic Details', [
              _field('Forest Name', _forestNameCtrl,
                  hint: 'Enter forest name', required: true),
              _field('Name of Camp', _campNameCtrl,
                  hint: 'Enter camp name', required: true),
            ]),

            _sectionCard('A. Journey by Vehicle', [
              _timeField('1. Time left camp (IST)', _vehStartTimeCtrl),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _field('2. Distance (km)', _vehDistCtrl,
                        hint: 'e.g., 12.5', type: TextInputType.number),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _field('3. Time taken (hrs)', _vehTimeTakenCtrl,
                        hint: 'e.g., 0.75', type: TextInputType.number),
                  ),
                ],
              ),
              const Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: EdgeInsets.only(top: 2, bottom: 6),
                  child: Text(
                    '4. Place reached by vehicle (GPS)',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1F2933),
                    ),
                  ),
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _field('Latitude (N)', _vehLatCtrl,
                        hint: 'e.g., 15.1394', type: TextInputType.number),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _field('Longitude (E)', _vehLongCtrl,
                        hint: 'e.g., 76.9214', type: TextInputType.number),
                  ),
                ],
              ),
              _dropdown(
                '5. Vehicle used',
                _vehicleUsed,
                _vehicleOptions,
                (v) => _vehicleUsed = v,
              ),
              if (_vehicleUsed == 'Other')
                _field('Specify vehicle', _vehicleOtherCtrl,
                    hint: 'Enter vehicle type'),
            ]),

            _sectionCard('B. Journey on Foot', [
              _timeField('6. Time started on foot (IST)', _footStartTimeCtrl),
              _field('7. Distance on foot (km, 2 dec.)', _footDistCtrl,
                  hint: 'e.g., 2.45', type: TextInputType.number),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _timeField('8. Arrival at plot (IST)', _plotArrivalCtrl),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _timeField('9. Departure (IST)', _plotDepartureCtrl),
                  ),
                ],
              ),
              _timeField('10. Time returned to camp (IST)', _campReturnCtrl),
              _dropdown(
                '11. Plot status (decides Part D or E)',
                _plotStatus,
                _plotStatusOptions,
                (v) => _plotStatus = v ?? _plotStatusOptions.first,
              ),
              if (_plotStatus == 'Other')
                _field('Specify plot status', _plotStatusOtherCtrl,
                    hint: 'Describe plot status'),
            ]),

            _sectionCard('C. Crew - Name of Person Who Did the Work', [
              _field('12. Compassing / Navigation', _crewNavCtrl,
                  hint: 'Enter name'),
              _field('13. Plot laid out by', _crewLayoutCtrl,
                  hint: 'Enter name'),
              _field('14. Tree enumeration', _crewTreeEnumCtrl,
                  hint: 'Enter name'),
              _field('15. Height measurement', _crewHeightCtrl,
                  hint: 'Enter name'),
              _field('16. Bark thickness & other', _crewBarkCtrl,
                  hint: 'Enter name'),
              _field('17. Bamboo enumeration', _crewBambooEnumCtrl,
                  hint: 'Enter name'),
              _field('18. Bamboo weight taken', _crewBambooWtCtrl,
                  hint: 'Enter name'),
              _field('19. Herbs/Shrubs/Climbers/Regen', _crewHerbsCtrl,
                  hint: 'Enter name'),
              _field('20. Soil & Forest floor data', _crewSoilCtrl,
                  hint: 'Enter name'),
            ]),

            if (_isPlotLaidOut)
              _sectionCard('D. Reference Tree (Plot Laid Out)', [
                for (int i = 0; i < _refTrees.length; i++)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7FAF7),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFD6E0D6)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ref. Tree ${i + 1}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: _forestGreen,
                            fontSize: 13.5,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _field('Spp code', _refTrees[i].sppCode,
                                  hint: 'e.g., 012'),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 2,
                              child: _field(
                                  'Species name', _refTrees[i].speciesName,
                                  hint: 'e.g., Tectona grandis'),
                            ),
                          ],
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _field(
                                  'Dist. to centre (m)', _refTrees[i].distM,
                                  hint: 'e.g., 4.5',
                                  type: TextInputType.number),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _field(
                                  'Bearing (°)', _refTrees[i].bearing,
                                  hint: '0 - 360',
                                  type: TextInputType.number),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
              ])
            else
              _sectionCard('E. If Plot Not Laid Out', [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _field('21. GPS Latitude (N)', _notLaidLatCtrl,
                          hint: 'e.g., 15.1394', type: TextInputType.number),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _field('GPS Longitude (E)', _notLaidLongCtrl,
                          hint: 'e.g., 76.9214', type: TextInputType.number),
                    ),
                  ],
                ),
                _dropdown(
                  '22. Reason',
                  _notLaidReason,
                  _notLaidReasonOptions,
                  (v) => _notLaidReason = v,
                ),
                if (_notLaidReason == 'Other')
                  _field('Specify reason', _notLaidReasonOtherCtrl,
                      hint: 'Enter reason'),
              ]),

            _sectionCard('F. Crew Leader & Remarks', [
              _field('23. Name of the Crew Leader', _crewLeaderCtrl,
                  hint: 'Enter crew leader name', required: true),
              _field('24. Remarks (up to 50 words)', _remarksCtrl,
                  hint: 'Enter any field observations', maxLines: 3),
              _dateField('Date', _dateCtrl),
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