import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../models/patient.dart';
import '../widgets/gradient_button.dart';

class AddPatientScreen extends StatefulWidget {
  const AddPatientScreen({super.key});

  @override
  State<AddPatientScreen> createState() => _AddPatientScreenState();
}

class _AddPatientScreenState extends State<AddPatientScreen> {
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _conditionController = TextEditingController();
  final _contactController = TextEditingController();
  final _notesController = TextEditingController();
  String _selectedGender = 'Male';
  IconData _selectedIcon = Icons.elderly;

  final List<Map<String, dynamic>> _avatarOptions = [
    {'icon': Icons.elderly, 'label': 'Male Elder'},
    {'icon': Icons.elderly_woman, 'label': 'Female Elder'},
    {'icon': Icons.person, 'label': 'Person'},
    {'icon': Icons.accessibility_new, 'label': 'Active'},
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _conditionController.dispose();
    _contactController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _save() {
    if (_nameController.text.isEmpty || _ageController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please fill in name and age'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    final patient = Patient(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text,
      age: int.tryParse(_ageController.text) ?? 0,
      gender: _selectedGender,
      condition: _conditionController.text.isEmpty
          ? 'Not specified'
          : _conditionController.text,
      emergencyContact: _contactController.text,
      notes: _notesController.text,
      avatarIcon: _selectedIcon,
    );

    Navigator.of(context).pop(patient);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppColors.cardShadow,
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 16,
              color: AppColors.textPrimary,
            ),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Add Patient',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            // Avatar Selector
            Center(
              child: Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  gradient: AppColors.lightGradient,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Icon(
                  _selectedIcon,
                  size: 44,
                  color: AppColors.blueDark,
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Icon Options
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: _avatarOptions.map((opt) {
                final isSelected = _selectedIcon == opt['icon'];
                return GestureDetector(
                  onTap: () =>
                      setState(() => _selectedIcon = opt['icon'] as IconData),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.blue
                          : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.blue
                            : AppColors.divider,
                      ),
                    ),
                    child: Icon(
                      opt['icon'] as IconData,
                      size: 22,
                      color: isSelected
                          ? Colors.white
                          : AppColors.textSecondary,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 28),
            // Form Fields
            _buildLabel('Full Name *'),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                hintText: 'Enter patient name',
                prefixIcon:
                    Icon(Icons.person_outline, color: AppColors.textHint),
              ),
            ),
            const SizedBox(height: 20),
            // Age & Gender Row
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Age *'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _ageController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          hintText: 'Age',
                          prefixIcon: Icon(Icons.cake_outlined,
                              color: AppColors.textHint),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Gender'),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.divider),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedGender,
                            isExpanded: true,
                            icon: const Icon(Icons.keyboard_arrow_down,
                                color: AppColors.textHint),
                            items: ['Male', 'Female', 'Other']
                                .map((g) => DropdownMenuItem(
                                      value: g,
                                      child: Text(g,
                                          style: GoogleFonts.inter(
                                              fontSize: 14)),
                                    ))
                                .toList(),
                            onChanged: (val) =>
                                setState(() => _selectedGender = val!),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildLabel('Medical Condition'),
            const SizedBox(height: 8),
            TextField(
              controller: _conditionController,
              decoration: const InputDecoration(
                hintText: 'e.g., Hypertension, Diabetes',
                prefixIcon: Icon(Icons.medical_information_outlined,
                    color: AppColors.textHint),
              ),
            ),
            const SizedBox(height: 20),
            _buildLabel('Emergency Contact'),
            const SizedBox(height: 8),
            TextField(
              controller: _contactController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                hintText: 'Phone number',
                prefixIcon:
                    Icon(Icons.phone_outlined, color: AppColors.textHint),
              ),
            ),
            const SizedBox(height: 20),
            _buildLabel('Notes'),
            const SizedBox(height: 8),
            TextField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Additional notes about the patient...',
                prefixIcon:
                    Icon(Icons.notes_rounded, color: AppColors.textHint),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 32),
            GradientButton(
              text: 'Save Patient',
              onPressed: _save,
              icon: Icons.save_rounded,
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
    );
  }
}
