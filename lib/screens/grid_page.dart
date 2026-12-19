import 'package:flutter/material.dart';
import 'forms_hub_page.dart';

class GridPage extends StatefulWidget {
  const GridPage({super.key});

  @override
  State<GridPage> createState() => _GridPageState();
}

class _GridPageState extends State<GridPage> {
  final _formKey = GlobalKey<FormState>();
  final _gridController = TextEditingController();

  @override
  void dispose() {
    _gridController.dispose();
    super.dispose();
  }

  void _continueToForms() {
    if (_formKey.currentState!.validate()) {
      final gridNumber = _gridController.text.trim();
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FormsHubPage(gridNumber: gridNumber),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryGreen = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Grid'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // State context card
                Card(
                  color: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: Color(0xFFC8D5C8)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(Icons.location_on, color: primaryGreen, size: 28),
                        const SizedBox(width: 12),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'State',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                            Text(
                              'Karnataka Forest Department',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'Grid Number',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _gridController,
                  decoration: const InputDecoration(
                    hintText: 'Enter survey grid number (e.g., G-104)',
                    prefixIcon: Icon(Icons.grid_on_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a Grid Number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _continueToForms,
                  child: const Text('Continue to Forms'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}