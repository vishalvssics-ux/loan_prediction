import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/state/app_state.dart';
import '../../../../core/widgets/common_widgets.dart';

class EmploymentDetailsScreen extends StatefulWidget {
  const EmploymentDetailsScreen({super.key});

  @override
  State<EmploymentDetailsScreen> createState() =>
      _EmploymentDetailsScreenState();
}

class _EmploymentDetailsScreenState extends State<EmploymentDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _employerController = TextEditingController();
  final _experienceController = TextEditingController();
  String _employmentType = 'Salaried';
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final p = context.read<AppState>().financialProfile;
      if (p.employerName.isNotEmpty) {
        _employerController.text = p.employerName;
      }
      if (p.yearsOfExperience > 0) {
        _experienceController.text = p.yearsOfExperience.toStringAsFixed(1);
      }
      _employmentType = p.employmentType;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _employerController.dispose();
    _experienceController.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    if (!_formKey.currentState!.validate()) return;
    final state = context.read<AppState>();
    await state.updateFinancialProfile(
      state.financialProfile.copyWith(
        employmentType: _employmentType,
        employerName: _employerController.text.trim(),
        yearsOfExperience:
            double.tryParse(_experienceController.text.trim()) ?? 0,
      ),
    );
    if (!mounted) return;
    Navigator.pushNamed(context, AppRoutes.monthlyIncomeDetails);
  }

  @override
  Widget build(BuildContext context) {
    return EmeraldHeaderScaffold(
      title: 'Employment Details',
      subtitle: 'Financial Information • Step 2 of 6',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const StepProgressHeader(
                currentStep: 2,
                totalSteps: 6,
                moduleLabel: 'Financial Information',
                title: 'Employment Details',
                subtitle: 'Enter your current employment details.',
              ),
              const SizedBox(height: 22),
              DropdownButtonFormField<String>(
                initialValue: _employmentType,
                decoration: const InputDecoration(
                  labelText: 'Employment Type',
                  prefixIcon: Icon(Icons.work_outline_rounded),
                ),
                items: const [
                  'Salaried',
                  'Self-Employed',
                  'Business Owner',
                  'Freelancer',
                ]
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) =>
                    setState(() => _employmentType = v ?? 'Salaried'),
              ),
              const SizedBox(height: 16),
              LabeledField(
                label: 'Company / Business Name',
                controller: _employerController,
                hint: 'Enter company or business name',
                icon: Icons.business_outlined,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Enter company or business name'
                    : null,
              ),
              const SizedBox(height: 16),
              LabeledField(
                label: 'Total Work Experience (Years)',
                controller: _experienceController,
                hint: 'Enter years of experience',
                icon: Icons.timeline_outlined,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (v) =>
                    (double.tryParse(v?.trim() ?? '') == null)
                        ? 'Enter valid work experience'
                        : null,
              ),
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: _next,
                child: const Text('Continue to Monthly Income'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
