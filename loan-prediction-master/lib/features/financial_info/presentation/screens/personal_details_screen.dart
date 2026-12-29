import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/state/app_state.dart';
import '../../../../core/widgets/common_widgets.dart';

class PersonalDetailsScreen extends StatefulWidget {
  const PersonalDetailsScreen({super.key});

  @override
  State<PersonalDetailsScreen> createState() => _PersonalDetailsScreenState();
}

class _PersonalDetailsScreenState extends State<PersonalDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ageController = TextEditingController();
  final _dependentsController = TextEditingController();
  String _maritalStatus = 'Single';
  String _education = 'Graduate';
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final p = context.read<AppState>().financialProfile;
      if (p.age > 0) _ageController.text = '${p.age}';
      if (p.dependents > 0) _dependentsController.text = '${p.dependents}';
      _maritalStatus = p.maritalStatus;
      _education = p.education;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _ageController.dispose();
    _dependentsController.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    if (!_formKey.currentState!.validate()) return;
    final state = context.read<AppState>();
    await state.updateFinancialProfile(
      state.financialProfile.copyWith(
        age: int.tryParse(_ageController.text.trim()) ?? 0,
        dependents: int.tryParse(_dependentsController.text.trim()) ?? 0,
        maritalStatus: _maritalStatus,
        education: _education,
      ),
    );
    if (!mounted) return;
    Navigator.pushNamed(context, AppRoutes.employmentDetails);
  }

  @override
  Widget build(BuildContext context) {
    return EmeraldHeaderScaffold(
      title: 'Personal Details',
      subtitle: 'Financial Information • Step 1 of 6',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const StepProgressHeader(
                currentStep: 1,
                totalSteps: 6,
                moduleLabel: 'Financial Information',
                title: 'Personal Details',
                subtitle: 'Enter your demographic details manually.',
              ),
              const SizedBox(height: 20),
              SectionCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    LabeledField(
                      label: 'Age (Years)',
                      controller: _ageController,
                      hint: 'Enter your age',
                      icon: Icons.cake_outlined,
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        final age = int.tryParse(v?.trim() ?? '');
                        if (age == null || age < 18 || age > 100) {
                          return 'Enter a valid age (18–100)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: _maritalStatus,
                      decoration: const InputDecoration(
                        labelText: 'Marital Status',
                        prefixIcon: Icon(Icons.family_restroom_outlined),
                      ),
                      items: const ['Single', 'Married', 'Divorced']
                          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _maritalStatus = v ?? 'Single'),
                    ),
                    const SizedBox(height: 16),
                    LabeledField(
                      label: 'Number of Dependents',
                      controller: _dependentsController,
                      hint: 'Enter number of dependents (e.g., 0, 1, 2)',
                      icon: Icons.groups_outlined,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: _education,
                      decoration: const InputDecoration(
                        labelText: 'Highest Education',
                        prefixIcon: Icon(Icons.school_outlined),
                      ),
                      items: const [
                        'Undergraduate',
                        'Graduate',
                        'Postgraduate',
                        'Other',
                      ]
                          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _education = v ?? 'Graduate'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              ElevatedButton(
                onPressed: _next,
                child: const Text('Continue to Employment Details'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
