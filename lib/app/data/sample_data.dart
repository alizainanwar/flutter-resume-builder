import 'models/resume.dart';

/// Clearly dummy sample person for template previews. No real details.
ResumeData sampleResume() => ResumeData(
  title: 'Sample CV',
  fullName: 'Jordan Avery',
  headline: 'Product Designer',
  email: 'jordan.avery@example.com',
  phone: '+1 555 010 2030',
  city: 'Springfield',
  website: 'jordanavery.example.com',
  summary:
      'Product designer with six years of experience turning complex workflows into calm, clear interfaces. '
      'I care about typography, honest research and shipping work people actually enjoy using.',
  education: [
    Education(
      school: 'Springfield State University',
      degree: 'BFA',
      field: 'Communication Design',
      start: '2014',
      end: '2018',
      details: 'Graduated with honours. Thesis on accessible design systems.',
    ),
  ],
  experience: [
    Experience(
      role: 'Senior Product Designer',
      company: 'Northwind Studio',
      location: 'Springfield',
      start: '2021',
      end: 'Present',
      description:
          'Lead designer for a B2B dashboard used by 40k teams.\nCut onboarding drop-off by 32% with a redesigned first-run flow.',
    ),
    Experience(
      role: 'Product Designer',
      company: 'Acme Labs',
      location: 'Riverton',
      start: '2018',
      end: '2021',
      description:
          'Designed mobile apps for retail and health clients.\nBuilt the studio design system used across 12 products.',
    ),
  ],
  skills: [
    'UX Research',
    'UI Design',
    'Design Systems',
    'Prototyping',
    'Figma',
    'Accessibility',
    'Motion',
    'HTML/CSS',
  ],
  projects: [
    Project(
      name: 'Calm Inbox',
      link: 'calminbox.example.com',
      description: 'A triage tool that groups email by intent instead of time.',
      tools: 'Figma, Flutter',
    ),
    Project(
      name: 'Trail Notes',
      link: 'trailnotes.example.com',
      description: 'Offline-first hiking journal with map annotations.',
      tools: 'Figma, Dart',
    ),
  ],
  languages: [
    LanguageItem(name: 'English', level: 'Native'),
    LanguageItem(name: 'Spanish', level: 'Conversational'),
  ],
);
