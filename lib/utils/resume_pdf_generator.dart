import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/resume_model.dart';

class ResumePdfGenerator {
  static pw.Document generate(ResumeModel resume) {
    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          _buildHeader(resume),
          pw.SizedBox(height: 16),
          if (resume.summary.isNotEmpty) ...[
            _buildSectionTitle('Summary'),
            pw.SizedBox(height: 6),
            pw.Text(resume.summary, style: const pw.TextStyle(fontSize: 11)),
            pw.SizedBox(height: 16),
          ],
          if (resume.skills.isNotEmpty) ...[
            _buildSectionTitle('Skills'),
            pw.SizedBox(height: 6),
            _buildSkills(resume.skills),
            pw.SizedBox(height: 16),
          ],
          if (resume.experiences.isNotEmpty) ...[
            _buildSectionTitle('Experience'),
            pw.SizedBox(height: 6),
            ...resume.experiences.map((e) => _buildExpItem(e)),
          ],
          if (resume.educations.isNotEmpty) ...[
            _buildSectionTitle('Education'),
            pw.SizedBox(height: 6),
            ...resume.educations.map((e) => _buildEduItem(e)),
          ],
        ],
      ),
    );

    return doc;
  }

  static pw.Widget _buildHeader(ResumeModel resume) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(20),
      decoration: pw.BoxDecoration(
        color: PdfColor.fromHex('#2563EB'),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Text(
            resume.name.isNotEmpty ? resume.name : 'Your Name',
            style: pw.TextStyle(
              fontSize: 22,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Wrap(
            spacing: 16,
            children: [
              if (resume.email.isNotEmpty) _contactItem(resume.email),
              if (resume.phone.isNotEmpty) _contactItem(resume.phone),
              if (resume.address.isNotEmpty) _contactItem(resume.address),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _contactItem(String text) {
    return pw.Text(
      text,
      style: const pw.TextStyle(fontSize: 10, color: PdfColors.white),
    );
  }

  static pw.Widget _buildSectionTitle(String title) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          title.toUpperCase(),
          style: pw.TextStyle(
            fontSize: 12,
            fontWeight: pw.FontWeight.bold,
            color: PdfColor.fromHex('#2563EB'),
            letterSpacing: 1.2,
          ),
        ),
        pw.Divider(color: PdfColor.fromHex('#2563EB'), thickness: 1.5),
      ],
    );
  }

  static pw.Widget _buildSkills(List<String> skills) {
    return pw.Wrap(
      spacing: 8,
      runSpacing: 6,
      children: skills.map((skill) {
        return pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: pw.BoxDecoration(
            color: PdfColor.fromHex('#DBEAFE'), // light blue
            borderRadius: pw.BorderRadius.circular(12),
          ),
          child: pw.Text(
            skill,
            style: pw.TextStyle(
              fontSize: 10,
              color: PdfColor.fromHex('#1D4ED8'),
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        );
      }).toList(),
    );
  }

  static pw.Widget _buildExpItem(ExperienceItem exp) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 12),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            exp.role.isNotEmpty ? exp.role : 'Role',
            style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            exp.company.isNotEmpty ? exp.company : 'Company',
            style: pw.TextStyle(
              fontSize: 11,
              color: PdfColor.fromHex('#2563EB'),
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          if (exp.duration.isNotEmpty)
            pw.Text(
              exp.duration,
              style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey),
            ),
          if (exp.description.isNotEmpty) ...[
            pw.SizedBox(height: 4),
            pw.Text(exp.description, style: const pw.TextStyle(fontSize: 10)),
          ],
          pw.SizedBox(height: 4),
          pw.Divider(color: PdfColors.grey300),
        ],
      ),
    );
  }

  static pw.Widget _buildEduItem(EducationItem edu) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 10),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            edu.degree.isNotEmpty ? edu.degree : 'Degree',
            style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            edu.school.isNotEmpty ? edu.school : 'School',
            style: pw.TextStyle(
              fontSize: 11,
              color: PdfColor.fromHex('#2563EB'),
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          if (edu.year.isNotEmpty)
            pw.Text(
              edu.year,
              style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey),
            ),
          pw.SizedBox(height: 4),
          pw.Divider(color: PdfColors.grey300),
        ],
      ),
    );
  }
}
