String newId() => DateTime.now().microsecondsSinceEpoch.toString();

class Education {
  Education({
    String? id,
    this.school = '',
    this.degree = '',
    this.field = '',
    this.start = '',
    this.end = '',
    this.details = '',
  }) : id = id ?? newId();
  final String id;
  String school, degree, field, start, end, details;
  Map<String, dynamic> toJson() => {
    'id': id,
    'school': school,
    'degree': degree,
    'field': field,
    'start': start,
    'end': end,
    'details': details,
  };
  factory Education.fromJson(Map<String, dynamic> j) => Education(
    id: j['id'] as String?,
    school: j['school'] as String? ?? '',
    degree: j['degree'] as String? ?? '',
    field: j['field'] as String? ?? '',
    start: j['start'] as String? ?? '',
    end: j['end'] as String? ?? '',
    details: j['details'] as String? ?? '',
  );
}

class Experience {
  Experience({
    String? id,
    this.role = '',
    this.company = '',
    this.location = '',
    this.start = '',
    this.end = '',
    this.description = '',
  }) : id = id ?? newId();
  final String id;
  String role, company, location, start, end, description;
  Map<String, dynamic> toJson() => {
    'id': id,
    'role': role,
    'company': company,
    'location': location,
    'start': start,
    'end': end,
    'description': description,
  };
  factory Experience.fromJson(Map<String, dynamic> j) => Experience(
    id: j['id'] as String?,
    role: j['role'] as String? ?? '',
    company: j['company'] as String? ?? '',
    location: j['location'] as String? ?? '',
    start: j['start'] as String? ?? '',
    end: j['end'] as String? ?? '',
    description: j['description'] as String? ?? '',
  );
}

class Project {
  Project({
    String? id,
    this.name = '',
    this.link = '',
    this.description = '',
    this.tools = '',
  }) : id = id ?? newId();
  final String id;
  String name, link, description, tools;
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'link': link,
    'description': description,
    'tools': tools,
  };
  factory Project.fromJson(Map<String, dynamic> j) => Project(
    id: j['id'] as String?,
    name: j['name'] as String? ?? '',
    link: j['link'] as String? ?? '',
    description: j['description'] as String? ?? '',
    tools: j['tools'] as String? ?? '',
  );
}

class LanguageItem {
  LanguageItem({String? id, this.name = '', this.level = 'Fluent'})
    : id = id ?? newId();
  final String id;
  String name, level;
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'level': level};
  factory LanguageItem.fromJson(Map<String, dynamic> j) => LanguageItem(
    id: j['id'] as String?,
    name: j['name'] as String? ?? '',
    level: j['level'] as String? ?? 'Fluent',
  );
}

class ResumeData {
  ResumeData({
    String? id,
    this.title = 'My CV',
    this.fullName = '',
    this.headline = '',
    this.email = '',
    this.phone = '',
    this.city = '',
    this.website = '',
    this.summary = '',
    List<Education>? education,
    List<Experience>? experience,
    List<String>? skills,
    List<Project>? projects,
    List<LanguageItem>? languages,
    this.templateId = 'modern',
    this.accentColor = 0xFF16233F,
    this.fontScale = 1.0,
    DateTime? updatedAt,
  }) : id = id ?? newId(),
       education = education ?? [],
       experience = experience ?? [],
       skills = skills ?? [],
       projects = projects ?? [],
       languages = languages ?? [],
       updatedAt = updatedAt ?? DateTime.now();

  final String id;
  String title, fullName, headline, email, phone, city, website, summary;
  List<Education> education;
  List<Experience> experience;
  List<String> skills;
  List<Project> projects;
  List<LanguageItem> languages;
  String templateId;
  int accentColor;
  double fontScale;
  DateTime updatedAt;

  String get displayName =>
      fullName.trim().isEmpty ? 'Your name' : fullName.trim();
  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'CV';
    return parts.take(2).map((e) => e[0].toUpperCase()).join();
  }

  /// 0..1 across the six form sections.
  double get completion {
    var score = 0.0;
    final personal = [
      fullName,
      headline,
      email,
      phone,
      city,
      summary,
    ].where((e) => e.trim().isNotEmpty).length;
    score += personal / 6;
    if (education.any((e) => e.school.trim().isNotEmpty)) score += 1;
    if (experience.any((e) => e.role.trim().isNotEmpty)) score += 1;
    if (skills.isNotEmpty) score += 1;
    if (projects.any((e) => e.name.trim().isNotEmpty)) score += 1;
    if (languages.any((e) => e.name.trim().isNotEmpty)) score += 1;
    return (score / 6).clamp(0, 1);
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'fullName': fullName,
    'headline': headline,
    'email': email,
    'phone': phone,
    'city': city,
    'website': website,
    'summary': summary,
    'education': education.map((e) => e.toJson()).toList(),
    'experience': experience.map((e) => e.toJson()).toList(),
    'skills': skills,
    'projects': projects.map((e) => e.toJson()).toList(),
    'languages': languages.map((e) => e.toJson()).toList(),
    'templateId': templateId,
    'accentColor': accentColor,
    'fontScale': fontScale,
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory ResumeData.fromJson(Map<String, dynamic> j) => ResumeData(
    id: j['id'] as String?,
    title: j['title'] as String? ?? 'My CV',
    fullName: j['fullName'] as String? ?? '',
    headline: j['headline'] as String? ?? '',
    email: j['email'] as String? ?? '',
    phone: j['phone'] as String? ?? '',
    city: j['city'] as String? ?? '',
    website: j['website'] as String? ?? '',
    summary: j['summary'] as String? ?? '',
    education: ((j['education'] as List?) ?? [])
        .map((e) => Education.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
    experience: ((j['experience'] as List?) ?? [])
        .map((e) => Experience.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
    skills: ((j['skills'] as List?) ?? []).map((e) => e.toString()).toList(),
    projects: ((j['projects'] as List?) ?? [])
        .map((e) => Project.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
    languages: ((j['languages'] as List?) ?? [])
        .map((e) => LanguageItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
    templateId: j['templateId'] as String? ?? 'modern',
    accentColor: (j['accentColor'] as num?)?.toInt() ?? 0xFF16233F,
    fontScale: (j['fontScale'] as num?)?.toDouble() ?? 1.0,
    updatedAt:
        DateTime.tryParse(j['updatedAt'] as String? ?? '') ?? DateTime.now(),
  );

  ResumeData copy({String? title}) {
    final j = toJson();
    j['id'] = newId();
    if (title != null) j['title'] = title;
    return ResumeData.fromJson(j);
  }
}
