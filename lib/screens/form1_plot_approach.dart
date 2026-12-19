import 'package:flutter/material.dart';

class Form1PlotApproachPage extends StatefulWidget {
  final String gridNumber;

  const Form1PlotApproachPage({super.key, required this.gridNumber});

  @override
  State<Form1PlotApproachPage> createState() => _Form1PlotApproachPageState();
}

class _Form1PlotApproachPageState extends State<Form1PlotApproachPage> {
  final _formKey = GlobalKey<FormState>();

  // Header fields
  final _forestNameCtrl = TextEditingController();
  final _campNameCtrl = TextEditingController();

  // Section A: Journey by Vehicle
  final _timeLeftCampCtrl = TextEditingController();
  final _vehicleDistCtrl = TextEditingController();
  final _vehicleTimeCtrl = TextEditingController();
  final _vehicleLatCtrl = TextEditingController();
  final _vehicleLngCtrl = TextEditingController();
  final _vehicleOtherCtrl = TextEditingController();
  String _vehicleUsed = 'Jeep/4x4';

  static const List<String> _vehicleOptions = [
    'Jeep/4x4',
    'Boat',
    'Two-wheeler',
    'Bus',
    'None (on foot from camp)',
    'Other',
  ];

  // Section B: Journey on Foot
  final _timeStartFootCtrl = TextEditingController();
  final _footDistCtrl = TextEditingController();
  final _timeArrivalCtrl = TextEditingController();
  final _timeDepartureCtrl = TextEditingController();
  final _timeReturnCampCtrl = TextEditingController();
  final _plotStatusOtherCtrl = TextEditingController();

  static const String _laidOutStatus =
      'Visited - plot laid out, all data collected';

  static const List<String> _plotStatusOptions = [
    'Visited - plot laid out, all data collected',
    'Visited & described, not laid out (steep slope / obstruction)',
    'Not approached - vicinity visited & described',
    'Not seen/inaccessible',
    'Other*',
  ];
  String _plotStatus = _laidOutStatus;

  // Section C: Crew - Name of person who did the work
  final _crewCompassingCtrl = TextEditingController();
  final _crewPlotLaidOutCtrl = TextEditingController();
  final _crewTreeEnumCtrl = TextEditingController();
  final _crewHeightCtrl = TextEditingController();
  final _crewBarkCtrl = TextEditingController();
  final _crewBambooEnumCtrl = TextEditingController();
  final _crewBambooWeightCtrl = TextEditingController();
  final _crewHerbsCtrl = TextEditingController();
  final _crewSoilCtrl = TextEditingController();

  // Section D: Reference Tree (3 rows)
  final List<TextEditingController> _refSppCode =
      List.generate(3, (_) => TextEditingController());
  final List<TextEditingController> _refSpeciesName =
      List.generate(3, (_) => TextEditingController());
  final List<TextEditingController> _refDistance =
      List.generate(3, (_) => TextEditingController());
  final List<TextEditingController> _refBearing =
      List.generate(3, (_) => TextEditingController());

  // Section E: If Plot Not Laid Out
  final _reachedLatCtrl = TextEditingController();
  final _reachedLngCtrl = TextEditingController();
  final _reasonOtherCtrl = TextEditingController();
  String _notLaidReason = 'Steep slope/cliff';

  static const List<String> _reasonOptions = [
    'Steep slope/cliff',
    'Wild animal risk',
    'River / water body',
    'Dense thicket',
    'Other',
  ];

  // Section F: Crew Leader & Remarks
  final _crewLeaderCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _dateCtrl.text =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
  }

  @override
  void dispose() {
    final all = [
      _forestNameCtrl,
      _campNameCtrl,
      _timeLeftCampCtrl,
      _vehicleDistCtrl,
      _vehicleTimeCtrl,
      _vehicleLatCtrl,
      _vehicleLngCtrl,
      _vehicleOtherCtrl,
      _timeStartFootCtrl,
      _footDistCtrl,
      _timeArrivalCtrl,
      _timeDepartureCtrl,
      _timeReturnCampCtrl,
      _plotStatusOtherCtrl,
      _crewCompassingCtrl,
      _crewPlotLaidOutCtrl,
      _crewTreeEnumCtrl,
      _crewHeightCtrl,
      _crewBarkCtrl,
      _crewBambooEnumCtrl,
      _crewBambooWeightCtrl,
      _crewHerbsCtrl,
      _crewSoilCtrl,
      ..._refSppCode,
      ..._refSpeciesName,
      ..._refDistance,
      ..._refBearing,
      _reachedLatCtrl,
      _reachedLngCtrl,
      _reasonOtherCtrl,
      _crewLeaderCtrl,
      _remarksCtrl,
      _dateCtrl,
    ];
    for (final c in all) {
      c.dispose();
    }
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Plot Approach Form saved for Grid ${widget.gridNumber}',
          ),
          backgroundColor: Theme.of(context).colorScheme.primary,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryGreen = Theme.of(context).colorScheme.primary;
    final bool isPlotLaidOut = _plotStatus == _laidOutStatus;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Form 1: Plot Approach'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Grid Number banner
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: primaryGreen.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: primaryGreen.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Grid Number: ${widget.gridNumber}',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: primaryGreen,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'NWPC 2023 • Items marked (opt) are optional',
                        style: TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Basic Info
                _sectionCard(
                  title: 'Basic Details',
                  children: [
                    _textField(
                      label: 'Forest Name',
                      controller: _forestNameCtrl,
                      hint: 'Enter forest name',
                      required: true,
                    ),
                    _textField(
                      label: 'Name of Camp',
                      controller: _campNameCtrl,
                      hint: 'Enter camp name',
                    ),
                  ],
                ),

                // Section A: Journey by Vehicle
                _sectionCard(
                  title: 'A. Journey by Vehicle',
                  children: [
                    _textField(
                      label: '1. Time left camp (IST)',
                      controller: _timeLeftCampCtrl,
                      hint: 'HH:MM hrs',
                    ),
                    _twoColRow(
                      _textField(
                        label: '2. Distance (km)',
                        controller: _vehicleDistCtrl,
                        hint: 'e.g., 12.5',
                        number: true,
                      ),
                      _textField(
                        label: '3. Time taken (hrs)',
                        controller: _vehicleTimeCtrl,
                        hint: 'e.g., 0.75',
                        number: true,
                      ),
                    ),
                    _fieldLabel('4. Place reached by vehicle (GPS)'),
                    _twoColRow(
                      _textField(
                        label: 'Latitude (N)',
                        controller: _vehicleLatCtrl,
                        hint: 'e.g., 15.1394',
                        number: true,
                      ),
                      _textField(
                        label: 'Longitude (E)',
                        controller: _vehicleLngCtrl,
                        hint: 'e.g., 76.9214',
                        number: true,
                      ),
                    ),
                    _dropdownField(
                      label: '5. Vehicle used',
                      value: _vehicleUsed,
                      items: _vehicleOptions,
                      onChanged: (val) => setState(() => _vehicleUsed = val!),
                    ),
                    if (_vehicleUsed == 'Other')
                      _textField(
                        label: 'Specify other vehicle',
                        controller: _vehicleOtherCtrl,
                        hint: 'Enter vehicle type',
                      ),
                  ],
                ),

                // Section B: Journey on Foot
                _sectionCard(
                  title: 'B. Journey on Foot',
                  children: [
                    _textField(
                      label: '6. Time started on foot to plot centre (IST)',
                      controller: _timeStartFootCtrl,
                      hint: 'HH:MM hrs',
                    ),
                    _textField(
                      label: '7. Distance on foot to plot centre (km, 2 dec.)',
                      controller: _footDistCtrl,
                      hint: 'e.g., 2.35',
                      number: true,
                    ),
                    _twoColRow(
                      _textField(
                        label: '8. Arrival at plot (IST)',
                        controller: _timeArrivalCtrl,
                        hint: 'HH:MM hrs',
                      ),
                      _textField(
                        label: '9. Departure (IST)',
                        controller: _timeDepartureCtrl,
                        hint: 'HH:MM hrs',
                      ),
                    ),
                    _textField(
                      label: '10. Time returned to camp (IST)',
                      controller: _timeReturnCampCtrl,
                      hint: 'HH:MM hrs',
                    ),
                    _dropdownField(
                      label: '11. Plot status (decides Part D or E)',
                      value: _plotStatus,
                      items: _plotStatusOptions,
                      onChanged: (val) => setState(() => _plotStatus = val!),
                    ),
                    if (_plotStatus == 'Other*')
                      _textField(
                        label: 'Specify other plot status',
                        controller: _plotStatusOtherCtrl,
                        hint: 'Enter plot status',
                      ),
                  ],
                ),

                // Section C: Crew
                _sectionCard(
                  title: 'C. Crew - Name of Person Who Did the Work',
                  children: [
                    _textField(
                      label: '12. Compassing / Navigation',
                      controller: _crewCompassingCtrl,
                      hint: 'Enter name',
                    ),
                    _textField(
                      label: '13. Plot laid out by (opt)',
                      controller: _crewPlotLaidOutCtrl,
                      hint: 'Enter name',
                    ),
                    _textField(
                      label: '14. Tree enumeration (opt)',
                      controller: _crewTreeEnumCtrl,
                      hint: 'Enter name',
                    ),
                    _textField(
                      label: '15. Height measurement (opt)',
                      controller: _crewHeightCtrl,
                      hint: 'Enter name',
                    ),
                    _textField(
                      label: '16. Bark thickness & other measurements (opt)',
                      controller: _crewBarkCtrl,
                      hint: 'Enter name',
                    ),
                    _textField(
                      label: '17. Bamboo enumeration (opt)',
                      controller: _crewBambooEnumCtrl,
                      hint: 'Enter name',
                    ),
                    _textField(
                      label: '18. Bamboo weight taken (opt)',
                      controller: _crewBambooWeightCtrl,
                      hint: 'Enter name',
                    ),
                    _textField(
                      label: '19. Herbs / Shrubs / Climbers / Regen data (opt)',
                      controller: _crewHerbsCtrl,
                      hint: 'Enter name',
                    ),
                    _textField(
                      label: '20. Soil & Forest floor data (opt)',
                      controller: _crewSoilCtrl,
                      hint: 'Enter name',
                    ),
                  ],
                ),

                // Section D OR E (automatically switches based on Plot Status)
                if (isPlotLaidOut)
                  _sectionCard(
                    title: 'D. Reference Tree (Plot Laid Out)',
                    children: List.generate(3, (index) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF6F8F6),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFD5DED5)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Ref. Tree ${index + 1}',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: primaryGreen,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _twoColRow(
                              _textField(
                                label: '30. Spp code',
                                controller: _refSppCode[index],
                                hint: 'Code',
                              ),
                              _textField(
                                label: '31. Species name',
                                controller: _refSpeciesName[index],
                                hint: 'Species',
                              ),
                            ),
                            _twoColRow(
                              _textField(
                                label: '32. Dist. to centre (m)',
                                controller: _refDistance[index],
                                hint: '2 dec.',
                                number: true,
                              ),
                              _textField(
                                label: '33. Bearing (°)',
                                controller: _refBearing[index],
                                hint: 'Degrees',
                                number: true,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  )
                else
                  _sectionCard(
                    title: 'E. Plot Not Laid Out - Place Approached',
                    children: [
                      _fieldLabel('21. GPS of place reached'),
                      _twoColRow(
                        _textField(
                          label: 'Latitude (N)',
                          controller: _reachedLatCtrl,
                          hint: 'e.g., 15.1394',
                          number: true,
                        ),
                        _textField(
                          label: 'Longitude (E)',
                          controller: _reachedLngCtrl,
                          hint: 'e.g., 76.9214',
                          number: true,
                        ),
                      ),
                      _dropdownField(
                        label: '22. Reason',
                        value: _notLaidReason,
                        items: _reasonOptions,
                        onChanged: (val) =>
                            setState(() => _notLaidReason = val!),
                      ),
                      if (_notLaidReason == 'Other')
                        _textField(
                          label: 'Specify other reason',
                          controller: _reasonOtherCtrl,
                          hint: 'Enter reason',
                        ),
                    ],
                  ),

                // Section F: Crew Leader & Remarks
                _sectionCard(
                  title: 'F. Crew Leader & Remarks',
                  children: [
                    _textField(
                      label: '23. Name of the Crew Leader',
                      controller: _crewLeaderCtrl,
                      hint: 'Enter crew leader name',
                      required: true,
                    ),
                    _textField(
                      label: '24. Remarks (up to 50 words)',
                      controller: _remarksCtrl,
                      hint: 'Enter remarks...',
                      maxLines: 3,
                    ),
                    _textField(
                      label: 'Date',
                      controller: _dateCtrl,
                      hint: 'DD/MM/YYYY',
                    ),
                  ],
                ),

                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: _submitForm,
                  child: const Text('Save & Submit Form 1'),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- Simple reusable helpers ---

  Widget _sectionCard({
    required String title,
    required List<Widget> children,
  }) {
    final primaryGreen = Theme.of(context).colorScheme.primary;
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFD5DED5)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: primaryGreen,
              ),
            ),
            const Divider(height: 20, color: Color(0xFFE3EAE3)),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _textField({
    required String label,
    required TextEditingController controller,
    String? hint,
    bool number = false,
    bool required = false,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fieldLabel(label),
          TextFormField(
            controller: controller,
            maxLines: maxLines,
            keyboardType: number
                ? const TextInputType.numberWithOptions(decimal: true)
                : TextInputType.text,
            decoration: InputDecoration(hintText: hint),
            validator: required
                ? (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Required';
                    }
                    return null;
                  }
                : null,
          ),
        ],
      ),
    );
  }

  Widget _dropdownField({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fieldLabel(label),
          DropdownButtonFormField<String>(
            value: value,
            isExpanded: true,
            items: items
                .map(
                  (item) => DropdownMenuItem(
                    value: item,
                    child: Text(
                      item,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                )
                .toList(),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _twoColRow(Widget left, Widget right) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        const SizedBox(width: 10),
        Expanded(child: right),
      ],
    );
  }
}