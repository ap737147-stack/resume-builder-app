import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/resume_model.dart';
import '../utils/colors.dart';
import '../widgets/section_card.dart';
import 'preview_screen.dart';

class EditResumeScreen extends StatefulWidget {
  final ResumeModel resume;

  const EditResumeScreen({super.key, required this.resume});

  @override
  State<EditResumeScreen> createState() => _EditResumeScreenState();
}

class _EditResumeScreenState extends State<EditResumeScreen> {
  // form key so we can call _formKey.currentState!.validate()
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _addressCtrl;
  late TextEditingController _summaryCtrl;
  late TextEditingController _skillCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.resume.name);
    _emailCtrl = TextEditingController(text: widget.resume.email);
    _phoneCtrl = TextEditingController(text: widget.resume.phone);
    _addressCtrl = TextEditingController(text: widget.resume.address);
    _summaryCtrl = TextEditingController(text: widget.resume.summary);
    _skillCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _summaryCtrl.dispose();
    _skillCtrl.dispose();
    super.dispose();
  }

  String? _validateName(String? val) {
    if (val == null || val.trim().isEmpty) return 'Name is required';
    if (val.trim().length < 2) return 'Name must be at least 2 characters';
    return null;
  }

  String? _validateEmail(String? val) {
    if (val == null || val.trim().isEmpty) return 'Email is required';

    // basic email pattern: something@something.something
    final emailRegex = RegExp(r'^[\w\.-]+@[\w\.-]+\.\w{2,}$');
    if (!emailRegex.hasMatch(val.trim())) {
      return 'Enter a valid email (e.g. john@example.com)';
    }
    return null;
  }

  String? _validatePhone(String? val) {
    if (val == null || val.trim().isEmpty) return 'Phone number is required';

    // strip spaces, dashes, brackets to check only digits
    final digitsOnly = val.replaceAll(RegExp(r'[\s\-\(\)\+]'), '');

    if (!RegExp(r'^\d+$').hasMatch(digitsOnly)) {
      return 'Phone must contain only numbers';
    }
    if (digitsOnly.length < 7 || digitsOnly.length > 15) {
      return 'Phone must be between 7 and 15 digits';
    }
    return null;
  }

  void _saveToModel() {
    widget.resume.name = _nameCtrl.text.trim();
    widget.resume.email = _emailCtrl.text.trim();
    widget.resume.phone = _phoneCtrl.text.trim();
    widget.resume.address = _addressCtrl.text.trim();
    widget.resume.summary = _summaryCtrl.text.trim();
  }

  void _goToPreview() {
    final isValid = _formKey.currentState!.validate();
    if (!isValid) {
      // scroll to top so user sees the errors
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fix the errors before previewing'),
          backgroundColor: Colors.redAccent,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    _saveToModel();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PreviewScreen(resume: widget.resume)),
    );
  }

  void _addSkill() {
    final skill = _skillCtrl.text.trim();
    if (skill.isEmpty) return;
    setState(() {
      widget.resume.skills.add(skill);
      _skillCtrl.clear();
    });
  }

  void _removeSkill(int index) {
    setState(() => widget.resume.skills.removeAt(index));
  }

  void _addExperience() {
    setState(() => widget.resume.experiences.add(ExperienceItem()));
  }

  void _removeExperience(int index) {
    setState(() => widget.resume.experiences.removeAt(index));
  }

  void _addEducation() {
    setState(() => widget.resume.educations.add(EducationItem()));
  }

  void _removeEducation(int index) {
    setState(() => widget.resume.educations.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Edit Resume'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          TextButton.icon(
            onPressed: _goToPreview,
            icon: const Icon(Icons.visibility, color: Colors.white),
            label: const Text('Preview', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),

      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SectionCard(
              title: 'Personal Info',
              icon: Icons.person_outline,
              child: Column(
                children: [
                  _buildValidatedField(
                    controller: _nameCtrl,
                    hint: 'Full Name',
                    icon: Icons.badge_outlined,
                    validator: _validateName,
                  ),
                  const SizedBox(height: 12),

                  _buildValidatedField(
                    controller: _emailCtrl,
                    hint: 'Email',
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: _validateEmail,
                  ),
                  const SizedBox(height: 12),

                  _buildValidatedField(
                    controller: _phoneCtrl,
                    hint: 'Phone',
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    validator: _validatePhone,

                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'[\d\+\-\s\(\)]'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  _buildValidatedField(
                    controller: _addressCtrl,
                    hint: 'Address',
                    icon: Icons.location_on_outlined,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            SectionCard(
              title: 'Summary',
              icon: Icons.notes_outlined,
              child: _buildValidatedField(
                controller: _summaryCtrl,
                hint: 'Write a short summary about yourself...',
                icon: null,
                maxLines: 4,
              ),
            ),

            const SizedBox(height: 16),

            SectionCard(
              title: 'Skills',
              icon: Icons.star_outline,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _skillCtrl,
                          decoration: const InputDecoration(
                            hintText: 'Add a skill (e.g. Flutter)',
                            border: OutlineInputBorder(),
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                          ),
                          onSubmitted: (_) => _addSkill(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _addSkill,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                        ),
                        child: const Text('Add'),
                      ),
                    ],
                  ),
                  if (widget.resume.skills.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(widget.resume.skills.length, (i) {
                        return Chip(
                          label: Text(widget.resume.skills[i]),
                          deleteIcon: const Icon(Icons.close, size: 16),
                          onDeleted: () => _removeSkill(i),
                          backgroundColor: AppColors.primary.withOpacity(0.1),
                          labelStyle: const TextStyle(color: AppColors.primary),
                        );
                      }),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 16),

            SectionCard(
              title: 'Experience',
              icon: Icons.work_outline,
              trailing: IconButton(
                onPressed: _addExperience,
                icon: const Icon(Icons.add_circle, color: AppColors.primary),
                tooltip: 'Add Experience',
              ),
              child: widget.resume.experiences.isEmpty
                  ? const Text(
                      'No experience added yet.',
                      style: TextStyle(color: AppColors.textGrey),
                    )
                  : Column(
                      children: List.generate(
                        widget.resume.experiences.length,
                        (i) => _buildExperienceForm(
                          widget.resume.experiences[i],
                          i,
                        ),
                      ),
                    ),
            ),

            const SizedBox(height: 16),

            SectionCard(
              title: 'Education',
              icon: Icons.school_outlined,
              trailing: IconButton(
                onPressed: _addEducation,
                icon: const Icon(Icons.add_circle, color: AppColors.primary),
                tooltip: 'Add Education',
              ),
              child: widget.resume.educations.isEmpty
                  ? const Text(
                      'No education added yet.',
                      style: TextStyle(color: AppColors.textGrey),
                    )
                  : Column(
                      children: List.generate(
                        widget.resume.educations.length,
                        (i) =>
                            _buildEducationForm(widget.resume.educations[i], i),
                      ),
                    ),
            ),

            const SizedBox(height: 24),

            ElevatedButton.icon(
              onPressed: _goToPreview,
              icon: const Icon(Icons.visibility),
              label: const Text('Preview Resume'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildValidatedField({
    required TextEditingController controller,
    required String hint,
    required IconData? icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      inputFormatters: inputFormatters,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: icon != null ? Icon(icon, size: 20) : null,
        border: const OutlineInputBorder(),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        // red border when there's an error
        errorBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.redAccent, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildExperienceForm(ExperienceItem exp, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.divider),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Experience ${index + 1}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textGrey,
                ),
              ),
              IconButton(
                onPressed: () => _removeExperience(index),
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                iconSize: 20,
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildSimpleField(
            initialValue: exp.company,
            hint: 'Company Name',
            onChanged: (v) => exp.company = v,
          ),
          const SizedBox(height: 8),
          _buildSimpleField(
            initialValue: exp.role,
            hint: 'Job Role',
            onChanged: (v) => exp.role = v,
          ),
          const SizedBox(height: 8),
          _buildSimpleField(
            initialValue: exp.duration,
            hint: 'Duration (e.g. Jan 2022 - Dec 2023)',
            onChanged: (v) => exp.duration = v,
          ),
          const SizedBox(height: 8),
          _buildSimpleField(
            initialValue: exp.description,
            hint: 'What did you do here?',
            onChanged: (v) => exp.description = v,
            maxLines: 3,
          ),
        ],
      ),
    );
  }

  Widget _buildEducationForm(EducationItem edu, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.divider),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Education ${index + 1}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textGrey,
                ),
              ),
              IconButton(
                onPressed: () => _removeEducation(index),
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                iconSize: 20,
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildSimpleField(
            initialValue: edu.school,
            hint: 'School / University',
            onChanged: (v) => edu.school = v,
          ),
          const SizedBox(height: 8),
          _buildSimpleField(
            initialValue: edu.degree,
            hint: 'Degree / Course',
            onChanged: (v) => edu.degree = v,
          ),
          const SizedBox(height: 8),
          _buildSimpleField(
            initialValue: edu.year,
            hint: 'Year (e.g. 2020 - 2024)',
            onChanged: (v) => edu.year = v,
          ),
        ],
      ),
    );
  }

  Widget _buildSimpleField({
    required String initialValue,
    required String hint,
    required ValueChanged<String> onChanged,
    int maxLines = 1,
  }) {
    return TextFormField(
      initialValue: initialValue,
      maxLines: maxLines,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hint,
        isDense: true,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
      ),
    );
  }
}
