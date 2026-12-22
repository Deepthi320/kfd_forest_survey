import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/photo_attachment_section.dart';

class Form2Page extends StatefulWidget {
  final String gridNumber;

  const Form2Page({super.key, required this.gridNumber});

  @override
  State<Form2Page> createState() => _Form2PageState();
}

class _Form2PageState extends State<Form2Page> {
  final _formKey = GlobalKey<FormState>();

  static const _forestGreen = Color(0xFF1B5E20);
  static const _bgColor = Color(0xFFF3F6F3);
  static const _cardBorder = Color(0xFFD6E0D6);

  String get _draftKey => 'draft_form2_${widget.gridNumber}';
  String get _statusKey => 'status_form2_${widget.gridNumber}';

  // General controllers
  final _rangeCtrl = TextEditingController();
  final _forestNameCtrl = TextEditingController();
  final _latCtrl = TextEditingController();
  final _longCtrl = TextEditingController();
  final _legalOtherCtrl = TextEditingController();
  final _landUseOtherCtrl = TextEditingController();
  final _clinometerCtrl = TextEditingController();
  final _altitudeCtrl = TextEditingController();
  final _soilColourOtherCtrl = TextEditingController();

  // Crop controllers
  final _crop1Name = TextEditingController();
  final _crop1Pct = TextEditingController();
  final _crop2Name = TextEditingController();
  final _crop2Pct = TextEditingController();
  final _crop3Name = TextEditingController();
  final _crop3Pct = TextEditingController();
  final _crop4Name = TextEditingController();
  final _crop4Pct = TextEditingController();

  final _topHt1Ctrl = TextEditingController();
  final _topHt2Ctrl = TextEditingController();
  final _topHt3Ctrl = TextEditingController();
  final _regenSpp1Ctrl = TextEditingController();
  final _regenSpp2Ctrl = TextEditingController();
  final _regenSpp3Ctrl = TextEditingController();
  final _inv1OtherCtrl = TextEditingController();
  final _inv2OtherCtrl = TextEditingController();

  // Other / Degraded Forest Survey controllers
  final _nearestRoadCtrl = TextEditingController();
  final _waterBodyOtherCtrl = TextEditingController();
  final _surveyDateCtrl = TextEditingController();
  final _inTreesCtrl = TextEditingController();
  final _densNCtrl = TextEditingController();
  final _densECtrl = TextEditingController();
  final _densSCtrl = TextEditingController();
  final _densWCtrl = TextEditingController();
  final _densCCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();

  // Dropdown selections
  String? _legalStatus;
  String? _landUse;
  String? _density;
  String? _wildlifeArea;
  String? _topography;
  String? _slope;
  String? _slopePosition;
  String? _altitudeSource;
  String? _aspect;
  String? _rockiness;
  String? _humus;
  String? _soilColour;
  String? _soilConsistency;
  String? _soilTexture;
  String? _coarseFragments;
  String? _soilDepth;
  String? _soilErosion;
  String? _standOrigin;
  String? _canopyLayer;
  String? _sizeClass;
  String? _regenIntensity;
  String? _girdling;
  String? _illicitFelling;
  String? _lopping;
  String? _fire;
  String? _grazing;
  String? _understorey;
  String? _grass;
  String? _inv1;
  String? _inv2;
  String? _inv1Extent;
  String? _inv2Extent;
  String? _bambooDensity;
  String? _bambooQuality;
  String? _bambooFlowering;
  String? _bambooRegen;
  String? _plantationPotential;
  String? _roadDistance;
  String? _waterBody;
  String? _riverDistance;
  String? _plotStatus;
  String? _bioticInfluence;
  String? _naturalCalamity;

  List<String> _photoPaths = [];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _surveyDateCtrl.text =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year.toString().substring(2)}';
    _loadDraft();
  }

  double get _avgTopHeight {
    final vals = [_topHt1Ctrl.text, _topHt2Ctrl.text, _topHt3Ctrl.text]
        .map((e) => double.tryParse(e.trim()))
        .whereType<double>()
        .toList();
    if (vals.isEmpty) return 0;
    return vals.reduce((a, b) => a + b) / vals.length;
  }

  double get _basalArea {
    final count = double.tryParse(_inTreesCtrl.text.trim()) ?? 0;
    return count * 1.5;
  }

  double get _avgDensiometer {
    final vals = [
      _densNCtrl.text,
      _densECtrl.text,
      _densSCtrl.text,
      _densWCtrl.text,
      _densCCtrl.text,
    ].map((e) => double.tryParse(e.trim())).whereType<double>().toList();
    if (vals.isEmpty) return 0;
    return vals.reduce((a, b) => a + b) / vals.length;
  }

  Future<void> _pickSurveyDate() async {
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
        final yy = picked.year.toString().substring(2);
        _surveyDateCtrl.text = '$dd/$mm/$yy';
      });
    }
  }

  Map<String, dynamic> _toMap() => {
        'range': _rangeCtrl.text,
        'forestName': _forestNameCtrl.text,
        'lat': _latCtrl.text,
        'long': _longCtrl.text,
        'legalStatus': _legalStatus,
        'legalOther': _legalOtherCtrl.text,
        'landUse': _landUse,
        'landUseOther': _landUseOtherCtrl.text,
        'density': _density,
        'wildlifeArea': _wildlifeArea,
        'topography': _topography,
        'clinometer': _clinometerCtrl.text,
        'slope': _slope,
        'slopePosition': _slopePosition,
        'altitude': _altitudeCtrl.text,
        'altitudeSource': _altitudeSource,
        'aspect': _aspect,
        'rockiness': _rockiness,
        'humus': _humus,
        'soilColour': _soilColour,
        'soilColourOther': _soilColourOtherCtrl.text,
        'soilConsistency': _soilConsistency,
        'soilTexture': _soilTexture,
        'coarseFragments': _coarseFragments,
        'soilDepth': _soilDepth,
        'soilErosion': _soilErosion,
        'standOrigin': _standOrigin,
        'crop1Name': _crop1Name.text,
        'crop1Pct': _crop1Pct.text,
        'crop2Name': _crop2Name.text,
        'crop2Pct': _crop2Pct.text,
        'crop3Name': _crop3Name.text,
        'crop3Pct': _crop3Pct.text,
        'crop4Name': _crop4Name.text,
        'crop4Pct': _crop4Pct.text,
        'canopyLayer': _canopyLayer,
        'topHt1': _topHt1Ctrl.text,
        'topHt2': _topHt2Ctrl.text,
        'topHt3': _topHt3Ctrl.text,
        'sizeClass': _sizeClass,
        'regenIntensity': _regenIntensity,
        'regenSpp1': _regenSpp1Ctrl.text,
        'regenSpp2': _regenSpp2Ctrl.text,
        'regenSpp3': _regenSpp3Ctrl.text,
        'girdling': _girdling,
        'illicitFelling': _illicitFelling,
        'lopping': _lopping,
        'fire': _fire,
        'grazing': _grazing,
        'understorey': _understorey,
        'grass': _grass,
        'inv1': _inv1,
        'inv1Other': _inv1OtherCtrl.text,
        'inv2': _inv2,
        'inv2Other': _inv2OtherCtrl.text,
        'inv1Extent': _inv1Extent,
        'inv2Extent': _inv2Extent,
        'bambooDensity': _bambooDensity,
        'bambooQuality': _bambooQuality,
        'bambooFlowering': _bambooFlowering,
        'bambooRegen': _bambooRegen,
        'plantationPotential': _plantationPotential,
        'nearestRoad': _nearestRoadCtrl.text,
        'roadDistance': _roadDistance,
        'waterBody': _waterBody,
        'waterBodyOther': _waterBodyOtherCtrl.text,
        'riverDistance': _riverDistance,
        'plotStatus': _plotStatus,
        'bioticInfluence': _bioticInfluence,
        'naturalCalamity': _naturalCalamity,
        'surveyDate': _surveyDateCtrl.text,
        'inTrees': _inTreesCtrl.text,
        'densN': _densNCtrl.text,
        'densE': _densECtrl.text,
        'densS': _densSCtrl.text,
        'densW': _densWCtrl.text,
        'densC': _densCCtrl.text,
        'remarks': _remarksCtrl.text,
        'photoPaths': _photoPaths,
      };

  Future<void> _loadDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_draftKey);
    if (raw == null) return;
    final data = jsonDecode(raw) as Map<String, dynamic>;
    setState(() {
      _rangeCtrl.text = data['range'] ?? '';
      _forestNameCtrl.text = data['forestName'] ?? '';
      _latCtrl.text = data['lat'] ?? '';
      _longCtrl.text = data['long'] ?? '';
      _legalStatus = data['legalStatus'];
      _legalOtherCtrl.text = data['legalOther'] ?? '';
      _landUse = data['landUse'];
      _landUseOtherCtrl.text = data['landUseOther'] ?? '';
      _density = data['density'];
      _wildlifeArea = data['wildlifeArea'];
      _topography = data['topography'];
      _clinometerCtrl.text = data['clinometer'] ?? '';
      _slope = data['slope'];
      _slopePosition = data['slopePosition'];
      _altitudeCtrl.text = data['altitude'] ?? '';
      _altitudeSource = data['altitudeSource'];
      _aspect = data['aspect'];
      _rockiness = data['rockiness'];
      _humus = data['humus'];
      _soilColour = data['soilColour'];
      _soilColourOtherCtrl.text = data['soilColourOther'] ?? '';
      _soilConsistency = data['soilConsistency'];
      _soilTexture = data['soilTexture'];
      _coarseFragments = data['coarseFragments'];
      _soilDepth = data['soilDepth'];
      _soilErosion = data['soilErosion'];
      _standOrigin = data['standOrigin'];
      _crop1Name.text = data['crop1Name'] ?? '';
      _crop1Pct.text = data['crop1Pct'] ?? '';
      _crop2Name.text = data['crop2Name'] ?? '';
      _crop2Pct.text = data['crop2Pct'] ?? '';
      _crop3Name.text = data['crop3Name'] ?? '';
      _crop3Pct.text = data['crop3Pct'] ?? '';
      _crop4Name.text = data['crop4Name'] ?? '';
      _crop4Pct.text = data['crop4Pct'] ?? '';
      _canopyLayer = data['canopyLayer'];
      _topHt1Ctrl.text = data['topHt1'] ?? '';
      _topHt2Ctrl.text = data['topHt2'] ?? '';
      _topHt3Ctrl.text = data['topHt3'] ?? '';
      _sizeClass = data['sizeClass'];
      _regenIntensity = data['regenIntensity'];
      _regenSpp1Ctrl.text = data['regenSpp1'] ?? '';
      _regenSpp2Ctrl.text = data['regenSpp2'] ?? '';
      _regenSpp3Ctrl.text = data['regenSpp3'] ?? '';
      _girdling = data['girdling'];
      _illicitFelling = data['illicitFelling'];
      _lopping = data['lopping'];
      _fire = data['fire'];
      _grazing = data['grazing'];
      _understorey = data['understorey'];
      _grass = data['grass'];
      _inv1 = data['inv1'];
      _inv1OtherCtrl.text = data['inv1Other'] ?? '';
      _inv2 = data['inv2'];
      _inv2OtherCtrl.text = data['inv2Other'] ?? '';
      _inv1Extent = data['inv1Extent'];
      _inv2Extent = data['inv2Extent'];
      _bambooDensity = data['bambooDensity'];
      _bambooQuality = data['bambooQuality'];
      _bambooFlowering = data['bambooFlowering'];
      _bambooRegen = data['bambooRegen'];
      _plantationPotential = data['plantationPotential'];
      _nearestRoadCtrl.text = data['nearestRoad'] ?? '';
      _roadDistance = data['roadDistance'];
      _waterBody = data['waterBody'];
      _waterBodyOtherCtrl.text = data['waterBodyOther'] ?? '';
      _riverDistance = data['riverDistance'];
      _plotStatus = data['plotStatus'];
      _bioticInfluence = data['bioticInfluence'];
      _naturalCalamity = data['naturalCalamity'];
      if ((data['surveyDate'] ?? '').toString().isNotEmpty) {
        _surveyDateCtrl.text = data['surveyDate'];
      }
      _inTreesCtrl.text = data['inTrees'] ?? '';
      _densNCtrl.text = data['densN'] ?? '';
      _densECtrl.text = data['densE'] ?? '';
      _densSCtrl.text = data['densS'] ?? '';
      _densWCtrl.text = data['densW'] ?? '';
      _densCCtrl.text = data['densC'] ?? '';
      _remarksCtrl.text = data['remarks'] ?? '';
      _photoPaths = List<String>.from(data['photoPaths'] ?? []);
    });
  }

  Future<void> _saveDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_draftKey, jsonEncode(_toMap()));
    await prefs.setString(_statusKey, 'Draft');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Form 2 saved as draft.')),
    );
  }

  Future<void> _submitForm() async {
    final missing = <String>[];
    if (_rangeCtrl.text.trim().isEmpty) missing.add('Range');
    if (_forestNameCtrl.text.trim().isEmpty) missing.add('Forest Name');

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
      const SnackBar(content: Text('Form 2 submitted offline (Pending Sync)!')),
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

  Widget _calcBadge(String text) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFE5EFE5),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFB8CEB8)),
        ),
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
    bool digitsOnly = false,
    int? maxLength,
    int maxLines = 1,
    String? hint,
    VoidCallback? onChanged,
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
              maxLength: maxLength,
              maxLines: maxLines,
              inputFormatters: [
                if (digitsOnly)
                  FilteringTextInputFormatter.digitsOnly
                else if (type == TextInputType.number)
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              onChanged: onChanged == null ? null : (_) => setState(onChanged),
              decoration: InputDecoration(
                hintText: hint,
                counterText: '',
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
              onTap: _pickSurveyDate,
              decoration: InputDecoration(
                hintText: 'Tap to select date',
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

  @override
  void dispose() {
    for (final c in [
      _rangeCtrl, _forestNameCtrl, _latCtrl, _longCtrl, _legalOtherCtrl,
      _landUseOtherCtrl, _clinometerCtrl, _altitudeCtrl, _soilColourOtherCtrl,
      _crop1Name, _crop1Pct, _crop2Name, _crop2Pct, _crop3Name, _crop3Pct,
      _crop4Name, _crop4Pct, _topHt1Ctrl, _topHt2Ctrl, _topHt3Ctrl,
      _regenSpp1Ctrl, _regenSpp2Ctrl, _regenSpp3Ctrl, _inv1OtherCtrl,
      _inv2OtherCtrl, _nearestRoadCtrl, _waterBodyOtherCtrl, _surveyDateCtrl,
      _inTreesCtrl, _densNCtrl, _densECtrl, _densSCtrl, _densWCtrl, _densCCtrl,
      _remarksCtrl,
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
        title: const Text('Form 2: Plot Description'),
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

            _sectionCard('General', [
              _field('Range', _rangeCtrl,
                  hint: 'Enter range name', required: true),
              _field('Forest Name', _forestNameCtrl,
                  hint: 'Enter forest name', required: true),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _field('Latitude (N)', _latCtrl,
                        hint: 'e.g., 15.1394', type: TextInputType.number),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _field('Longitude (E)', _longCtrl,
                        hint: 'e.g., 76.9214', type: TextInputType.number),
                  ),
                ],
              ),
              _dropdown('1. Legal status', _legalStatus, const [
                'Reserved Forest', 'Protected Forest', 'Unclassed forest',
                'Village forest', 'Sec-4 notified', 'Deemed forest',
                'Private forest/land', 'Other',
              ], (v) => _legalStatus = v),
              if (_legalStatus == 'Other')
                _field('Specify legal status', _legalOtherCtrl,
                    hint: 'Enter legal status'),
              _dropdown('2. Land use', _landUse, const [
                'Closed/very dense forest (canopy ≥70%)',
                'Dense forest (40-69%)', 'Open forest (10-39%)',
                'Scrub (<10%, stunted)', 'Bamboo brakes',
                'Young forestry plantation', 'Shifting cultivation',
                'Trees in line (road/canal/rail)',
                'Forest road, depot, nursery, colony',
                'Grassland (Govt.)', 'Barren/blank land',
                'Agriculture - no trees around', 'Agriculture - with trees around',
                'Non-forestry plantation', 'Habitation', 'Water body', 'Other',
              ], (v) => _landUse = v),
              if (_landUse == 'Other')
                _field('Specify land use', _landUseOtherCtrl,
                    hint: 'Enter land use'),
              _dropdown('3. Density (young/non-forestry plantation)', _density, const [
                'Very dense (≥70%)', 'Mod. dense (40-69%)',
                'Open (10-39%)', 'Scrub (<10%)', 'Not applicable',
              ], (v) => _density = v),
              _dropdown('4. Wildlife protected area', _wildlifeArea, const [
                'National Park', 'Conservation Reserve', 'Wildlife Sanctuary',
                'Tiger Reserve', 'Community Reserve', 'Not a protected area',
              ], (v) => _wildlifeArea = v),
            ]),

            _sectionCard('Terrain Data', [
              _dropdown('5. General topography', _topography, const [
                'Flat', 'Gently rolling', 'Hilly', 'Very hilly',
              ], (v) => _topography = v),
              _dropdown('6. Slope', _slope, const [
                'Flat (0-3°)', 'Gentle (4-15°)', 'Steep (16-40°)', 'Very steep (>40°)',
              ], (v) => _slope = v),
              _field(
                'Clinometer reading: % (3 digits)',
                _clinometerCtrl,
                hint: 'e.g., 015',
                type: TextInputType.number,
                digitsOnly: true,
                maxLength: 3,
              ),
              _dropdown('7. Position on slope', _slopePosition, const [
                'Ridge top', 'Plateau', 'Upper 1/3 of slope', 'Middle 1/3 of slope',
                'Lower 1/3 of slope', 'Valley bottom', 'Flat land',
                'Shallow ravine (<5 m deep)', 'Deep ravine (>5 m deep)',
              ], (v) => _slopePosition = v),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _field('8. Altitude (m MSL)', _altitudeCtrl,
                        hint: 'e.g., 650', type: TextInputType.number),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _dropdown('Source', _altitudeSource,
                        const ['GPS', 'Toposheet'], (v) => _altitudeSource = v),
                  ),
                ],
              ),
              _dropdown('9. Aspect', _aspect, const [
                'North', 'North-East', 'East', 'South-East',
                'South', 'South-West', 'West', 'North-West', 'No aspect (flat)',
              ], (v) => _aspect = v),
              _dropdown('10. Rockiness (rock cover)', _rockiness, const [
                'High (>80% area)', 'Medium (30-80%)', 'Low (<30%)', 'No rock',
              ], (v) => _rockiness = v),
            ]),

            _sectionCard('Soil Data', [
              _dropdown('11. Humus (depth)', _humus, const [
                'Shallow (<5 cm)', 'Medium (5-10 cm)', 'Deep (≥10 cm)', 'No humus',
              ], (v) => _humus = v),
              _dropdown('12. Soil colour', _soilColour, const [
                'Black', 'Brown', 'Red', 'No soil', 'Other',
              ], (v) => _soilColour = v),
              if (_soilColour == 'Other')
                _field('Specify soil colour', _soilColourOtherCtrl,
                    hint: 'Enter soil colour'),
              _dropdown('13. Soil consistency', _soilConsistency, const [
                'Friable', 'Slightly compact', 'Compact', 'Cemented', 'No soil',
              ], (v) => _soilConsistency = v),
              _dropdown('14. Soil texture', _soilTexture, const [
                'Clayey', 'Clay loam', 'Loam', 'Sandy loam', 'Sandy', 'No soil',
              ], (v) => _soilTexture = v),
              _dropdown('15. Coarse fragments (>50% area)', _coarseFragments, const [
                'Loose stones (>25 cm)', 'Bouldery (8-25 cm)', 'Gravelly (<8 cm)', 'None', 'No soil',
              ], (v) => _coarseFragments = v),
              _dropdown('16. Soil depth', _soilDepth, const [
                'Very shallow (<15 cm)', 'Shallow (15-30 cm)',
                'Medium (30-90 cm)', 'Deep (≥90 cm)', 'No soil',
              ], (v) => _soilDepth = v),
              _dropdown('17. Soil erosion', _soilErosion, const [
                'Heavy - deep gullies, ravines, land slips',
                'Moderate - mild gullies and rills',
                'Mild - slight surface erosion', 'No erosion',
              ], (v) => _soilErosion = v),
            ]),

            _sectionCard('Crop Data', [
              _dropdown('18. Origin of stand', _standOrigin, const [
                'Natural - seed origin', 'Natural - coppice origin',
                'Man-made (plantation)', 'Not applicable',
              ], (v) => _standOrigin = v),
              const Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: EdgeInsets.only(bottom: 6),
                  child: Text(
                    '19. Crop composition (major species)',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1F2933),
                    ),
                  ),
                ),
              ),
              for (final pair in [
                ['1.', _crop1Name, _crop1Pct],
                ['2.', _crop2Name, _crop2Pct],
                ['3.', _crop3Name, _crop3Pct],
                ['4.', _crop4Name, _crop4Pct],
              ])
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: _field('${pair[0]} Species',
                          pair[1] as TextEditingController,
                          hint: 'Species name'),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _field('%', pair[2] as TextEditingController,
                          hint: 'e.g., 40', type: TextInputType.number),
                    ),
                  ],
                ),
              _dropdown('20. Canopy layer/storey', _canopyLayer, const [
                'No storey', 'One storeyed', 'Two storeyed', 'Three or more storeyed',
              ], (v) => _canopyLayer = v),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _field('21. Tree 1 (m)', _topHt1Ctrl,
                        hint: 'm', type: TextInputType.number, onChanged: () {}),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _field('Tree 2 (m)', _topHt2Ctrl,
                        hint: 'm', type: TextInputType.number, onChanged: () {}),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _field('Tree 3 (m)', _topHt3Ctrl,
                        hint: 'm', type: TextInputType.number, onChanged: () {}),
                  ),
                ],
              ),
              _calcBadge('Average top height: ${_avgTopHeight.toStringAsFixed(2)} m'),
              _dropdown('22. Size class', _sizeClass, const [
                'Regeneration (<10 cm DBH)', 'Pole crop (10-20 cm)',
                'Small timber (20-30 cm)', 'Big timber (≥30 cm)', 'Mixed sizes',
              ], (v) => _sizeClass = v),
              _dropdown('23. Intensity of regeneration', _regenIntensity, const [
                'Adequate', 'Inadequate', 'Absent',
              ], (v) => _regenIntensity = v),
              _field('24. Regen species 1', _regenSpp1Ctrl, hint: 'Species name'),
              _field('Regen species 2', _regenSpp2Ctrl, hint: 'Species name'),
              _field('Regen species 3', _regenSpp3Ctrl, hint: 'Species name'),
              _dropdown('25. Injuries due to girdling', _girdling,
                  const ['Heavy', 'Moderate', 'Mild/Light', 'Nil (not seen)'],
                  (v) => _girdling = v),
              _dropdown('26. Injuries due to illicit felling', _illicitFelling,
                  const ['Heavy', 'Moderate', 'Mild/Light', 'Nil (not seen)'],
                  (v) => _illicitFelling = v),
              _dropdown('27. Lopping for fodder etc.', _lopping,
                  const ['Heavy', 'Moderate', 'Mild/Light', 'Nil (not seen)'],
                  (v) => _lopping = v),
              _dropdown('28. Fire incidence', _fire,
                  const ['Heavy', 'Moderate', 'Occasional', 'No fire'],
                  (v) => _fire = v),
              _dropdown('29. Grazing incidence', _grazing,
                  const ['Heavy', 'Moderate', 'Light', 'No grazing'],
                  (v) => _grazing = v),
              _dropdown('30. Understorey vegetation', _understorey, const [
                'Very dense (>50%)', 'Dense (25-50%)', 'Moderate (10-25%)',
                'Scanty (<10%)', 'Absent',
              ], (v) => _understorey = v),
              _dropdown('31. Presence of grass', _grass, const [
                'Very dense (>50%)', 'Dense (25-50%)', 'Moderate (10-25%)',
                'Scanty (<10%)', 'Absent',
              ], (v) => _grass = v),
              _dropdown('32. Most occurring invasive species', _inv1, const [
                'Lantana camara', 'Chromolaena odorata', 'Parthenium hysterophorus',
                'Prosopis juliflora', 'Mikania micrantha', 'Ageratum conyzoides',
                'Senna (Cassia) tora', 'Hyptis suaveolens', 'None', 'Other',
              ], (v) => _inv1 = v),
              if (_inv1 == 'Other')
                _field('Specify invasive species 1', _inv1OtherCtrl,
                    hint: 'Enter species name'),
              _dropdown('33. 2nd most occurring invasive species', _inv2, const [
                'Lantana camara', 'Chromolaena odorata', 'Parthenium hysterophorus',
                'Prosopis juliflora', 'Mikania micrantha', 'Ageratum conyzoides',
                'Senna (Cassia) tora', 'Hyptis suaveolens', 'None', 'Other',
              ], (v) => _inv2 = v),
              if (_inv2 == 'Other')
                _field('Specify invasive species 2', _inv2OtherCtrl,
                    hint: 'Enter species name'),
              _dropdown('34. Extent of most occurring invasive', _inv1Extent, const [
                'Very dense (>50%)', 'Dense (25-50%)', 'Moderate (10-25%)', 'Scanty (<10%)',
              ], (v) => _inv1Extent = v),
              _dropdown('35. Extent of 2nd invasive', _inv2Extent, const [
                'Very dense (>50%)', 'Dense (25-50%)', 'Moderate (10-25%)', 'Scanty (<10%)',
              ], (v) => _inv2Extent = v),
            ]),

            _sectionCard('Bamboo Data', [
              _dropdown('36. Bamboo density', _bambooDensity, const [
                'Pure (>200/>12000)', 'Very dense (151-200/9001-12000)',
                'Dense (101-150/6001-9000)', 'Mod. dense (51-100/3001-6000)',
                'Scattered (21-50/1201-3000)', 'Sparse (1-20/10-1200)',
                'Present, clumps hacked', 'Regeneration (clumps not formed)', 'No bamboo',
              ], (v) => _bambooDensity = v),
              _dropdown('37. Bamboo quality (D. strictus)', _bambooQuality, const [
                'Site I (≥9 m)', 'Site II (6-9 m)', 'Site III (2-6 m)',
                'Regeneration crop', 'Not applicable',
              ], (v) => _bambooQuality = v),
              _dropdown('38. Bamboo flowering', _bambooFlowering,
                  const ['Gregarious', 'Sporadic (<10%)', 'No flowering'],
                  (v) => _bambooFlowering = v),
              _dropdown('39. Bamboo regeneration', _bambooRegen,
                  const ['Dense', 'Medium', 'Scattered', 'Absent'],
                  (v) => _bambooRegen = v),
            ]),

            _sectionCard('Other', [
              _dropdown('40. Plantation potential', _plantationPotential, const [
                'Plantable', 'Un-plantable (slope >40° or soil <20 cm)',
                'Not applicable (density ≥40%)',
              ], (v) => _plantationPotential = v),
              _dropdown('41. Distance from road (km)', _roadDistance, const [
                '<1', '1-3', '3-5', '5-7', '7-10', '10-15', '>15 (NA)',
              ], (v) => _roadDistance = v),
              _field('Nearest motorable road (name/type)', _nearestRoadCtrl,
                  hint: 'Enter road name or type'),
              _dropdown('42. Water bodies in vicinity', _waterBody, const [
                'River', 'Perennial stream', 'Seasonal stream / nala',
                'Pond/tank', 'Check dam/waterhole', 'Lake/reservoir',
                'Spring', 'None', 'Other',
              ], (v) => _waterBody = v),
              if (_waterBody == 'Other')
                _field('Specify water body', _waterBodyOtherCtrl,
                    hint: 'Enter water body'),
              _dropdown('43. Distance from river/stream (m)', _riverDistance, const [
                '<25', '25-50', '50-75', '75-100', '>100 (NA)',
              ], (v) => _riverDistance = v),
              _dropdown('44. Plot status', _plotStatus, const [
                'Visited - all data collected',
                'Visited & described, not laid out (steep / obstruction)',
                'Not approached - vicinity visited & described',
                'Not seen/inaccessible', 'Other',
              ], (v) => _plotStatus = v),
            ]),

            _sectionCard('Degraded Forest Survey', [
              _dropdown('45. Biotic influence', _bioticInfluence, const [
                'Heavily degraded', 'Moderately degraded', 'Mildly degraded', 'Not degraded',
              ], (v) => _bioticInfluence = v),
              _dropdown('46. Natural calamity', _naturalCalamity, const [
                'Heavily degraded', 'Moderately degraded', 'Mildly degraded', 'Not degraded',
              ], (v) => _naturalCalamity = v),
              _dateField('47. Date of survey (dd/mm/yy)', _surveyDateCtrl),
              _field(
                "48. No. of 'in' trees counted (BAF 1.5)",
                _inTreesCtrl,
                hint: 'e.g., 12',
                type: TextInputType.number,
                digitsOnly: true,
                onChanged: () {},
              ),
              _calcBadge('Basal area: ${_basalArea.toStringAsFixed(5)} m²/ha'),
              const Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: EdgeInsets.only(bottom: 6),
                  child: Text(
                    '49. Canopy density by densiometer (%)',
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
                    child: _field('N %', _densNCtrl,
                        hint: '%', type: TextInputType.number, onChanged: () {}),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _field('E %', _densECtrl,
                        hint: '%', type: TextInputType.number, onChanged: () {}),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _field('S %', _densSCtrl,
                        hint: '%', type: TextInputType.number, onChanged: () {}),
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _field('W %', _densWCtrl,
                        hint: '%', type: TextInputType.number, onChanged: () {}),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _field('Centre %', _densCCtrl,
                        hint: '%', type: TextInputType.number, onChanged: () {}),
                  ),
                ],
              ),
              _calcBadge(
                'Average canopy density: ${_avgDensiometer.toStringAsFixed(2)}%',
              ),
              _field('50. Remarks', _remarksCtrl,
                  hint: 'Enter any field observations', maxLines: 3),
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