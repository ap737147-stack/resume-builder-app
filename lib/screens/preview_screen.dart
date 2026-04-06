import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import '../models/resume_model.dart';
import '../utils/colors.dart';
import '../utils/resume_pdf_generator.dart';
import '../widgets/section_card.dart';
import '../widgets/skill_chip.dart';

class PreviewScreen extends StatefulWidget {
  final ResumeModel resume;

  const PreviewScreen({super.key, required this.resume});

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  bool _isGenerating = false;

  Future<void> _downloadPdf() async {
    setState(() => _isGenerating = true);

    try {
      final doc = ResumePdfGenerator.generate(widget.resume);
      final pdfBytes = await doc.save();

      final fileName =
          '${widget.resume.name.isNotEmpty ? widget.resume.name : 'resume'}_resume.pdf';

      if (kIsWeb) {
        await Printing.layoutPdf(
          onLayout: (_) async => pdfBytes,
          name: fileName,
        );
      } else {
        await Printing.sharePdf(bytes: pdfBytes, filename: fileName);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to generate PDF: $e')));
      }
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Resume Preview'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          _isGenerating
              ? const Padding(
                  padding: EdgeInsets.all(14),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  ),
                )
              : IconButton(
                  onPressed: _downloadPdf,
                  icon: const Icon(Icons.download),
                  tooltip: 'Download PDF',
                ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderCard(),
            const SizedBox(height: 16),

            if (widget.resume.summary.isNotEmpty)
              SectionCard(
                title: 'Summary',
                icon: Icons.notes_outlined,
                child: Text(
                  widget.resume.summary,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textDark,
                    height: 1.6,
                  ),
                ),
              ),

            if (widget.resume.summary.isNotEmpty) const SizedBox(height: 16),

            if (widget.resume.skills.isNotEmpty)
              SectionCard(
                title: 'Skills',
                icon: Icons.star_outline,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: widget.resume.skills
                      .map((skill) => SkillChip(label: skill))
                      .toList(),
                ),
              ),

            if (widget.resume.skills.isNotEmpty) const SizedBox(height: 16),

            if (widget.resume.experiences.isNotEmpty)
              SectionCard(
                title: 'Experience',
                icon: Icons.work_outline,
                child: Column(
                  children: widget.resume.experiences
                      .map((exp) => _buildExpItem(exp))
                      .toList(),
                ),
              ),

            if (widget.resume.experiences.isNotEmpty)
              const SizedBox(height: 16),

            if (widget.resume.educations.isNotEmpty)
              SectionCard(
                title: 'Education',
                icon: Icons.school_outlined,
                child: Column(
                  children: widget.resume.educations
                      .map((edu) => _buildEduItem(edu))
                      .toList(),
                ),
              ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isGenerating ? null : _downloadPdf,
                icon: _isGenerating
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.download),
                label: Text(_isGenerating ? 'Generating...' : 'Download PDF'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: Colors.white.withOpacity(0.2),
            child: Text(
              widget.resume.name.isNotEmpty
                  ? widget.resume.name[0].toUpperCase()
                  : '?',
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            widget.resume.name.isNotEmpty ? widget.resume.name : 'Your Name',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          if (widget.resume.email.isNotEmpty)
            _buildInfoRow(Icons.email_outlined, widget.resume.email),
          if (widget.resume.phone.isNotEmpty)
            _buildInfoRow(Icons.phone_outlined, widget.resume.phone),
          if (widget.resume.address.isNotEmpty)
            _buildInfoRow(Icons.location_on_outlined, widget.resume.address),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white70),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(fontSize: 13, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildExpItem(ExperienceItem exp) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            exp.role.isNotEmpty ? exp.role : 'Role',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            exp.company.isNotEmpty ? exp.company : 'Company',
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (exp.duration.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              exp.duration,
              style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
            ),
          ],
          if (exp.description.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              exp.description,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textDark,
                height: 1.5,
              ),
            ),
          ],
          const Divider(color: AppColors.divider, height: 20),
        ],
      ),
    );
  }

  Widget _buildEduItem(EducationItem edu) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            edu.degree.isNotEmpty ? edu.degree : 'Degree',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            edu.school.isNotEmpty ? edu.school : 'School',
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (edu.year.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              edu.year,
              style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
            ),
          ],
          const Divider(color: AppColors.divider, height: 16),
        ],
      ),
    );
  }
}
