class ResumeModel {
  String name;
  String email;
  String phone;
  String address;
  String summary;
  List<ExperienceItem> experiences;
  List<EducationItem> educations;
  List<String> skills;

  ResumeModel({
    this.name = '',
    this.email = '',
    this.phone = '',
    this.address = '',
    this.summary = '',
    List<ExperienceItem>? experiences,
    List<EducationItem>? educations,
    List<String>? skills,
  }) : experiences = experiences ?? [],
       educations = educations ?? [],
       skills = skills ?? [];
}

class ExperienceItem {
  String company;
  String role;
  String duration;
  String description;

  ExperienceItem({
    this.company = '',
    this.role = '',
    this.duration = '',
    this.description = '',
  });
}

class EducationItem {
  String school;
  String degree;
  String year;

  EducationItem({this.school = '', this.degree = '', this.year = ''});
}
