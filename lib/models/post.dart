class Candidate {
  const Candidate({
    this.id = '',
    this.firstName = '',
    this.lastName = '',
    this.headline = '',
    this.bio = '',
    this.profileImageUrl = '',
    this.skills = const [],
    this.yearsExperience = 0,
    this.matchScore = 0,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String headline;
  final String bio;
  final String profileImageUrl;
  final List<String> skills;
  final int yearsExperience;
  final double matchScore;

  factory Candidate.fromJson(Map<String, dynamic> json) {
    return Candidate(
      id: (json['id'] ?? '') as String,
      firstName: (json['first_name'] ?? json['firstName'] ?? '') as String,
      lastName: (json['last_name'] ?? json['lastName'] ?? '') as String,
      headline: (json['headline'] ?? '') as String,
      bio: (json['bio'] ?? '') as String,
      profileImageUrl:
          (json['profile_image_url'] ?? json['profileImageUrl'] ?? '') as String,
      skills: List<String>.from(json['skills'] as List? ?? const []),
      yearsExperience:
          (json['years_experience'] ?? json['yearsExperience'] ?? 0) as int,
      matchScore:
          ((json['match_score'] ?? json['matchScore'] ?? 0) as num).toDouble(),
    );
  }

  String getFullName() => '$firstName $lastName';

  String getCandidateInfo() {
    return '''$yearsExperience years | Match: ${matchScore.toStringAsFixed(0)}%''';
  }

  @override
  bool operator ==(Object other) {
    return other is Candidate &&
        other.id == id &&
        other.firstName == firstName &&
        other.lastName == lastName &&
        other.headline == headline &&
        other.bio == bio &&
        other.profileImageUrl == profileImageUrl &&
        _listEquals(other.skills, skills) &&
        other.yearsExperience == yearsExperience &&
        other.matchScore == matchScore;
  }

  @override
  int get hashCode => Object.hash(
        id,
        firstName,
        lastName,
        headline,
        bio,
        profileImageUrl,
        Object.hashAll(skills),
        yearsExperience,
        matchScore,
      );
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

List<Candidate> candidates = [
  Candidate(
    id: '0',
    firstName: 'Alice',
    lastName: 'Johnson',
    headline: 'Senior Flutter Developer',
    bio: 'Experienced mobile developer with 7 years in Flutter and iOS development.',
    profileImageUrl: 'assets/profile_pics/alice.webp',
    skills: ['Flutter', 'Dart', 'Firebase', 'REST APIs'],
    yearsExperience: 7,
    matchScore: 95,
  ),
  Candidate(
    id: '1',
    firstName: 'Robert',
    lastName: 'Chen',
    headline: 'Full Stack Developer',
    bio: 'Full stack specialist with expertise in React, Node.js and cloud technologies.',
    profileImageUrl: 'assets/profile_pics/robert.webp',
    skills: ['React', 'Node.js', 'PostgreSQL', 'AWS'],
    yearsExperience: 6,
    matchScore: 88,
  ),
  Candidate(
    id: '2',
    firstName: 'Sarah',
    lastName: 'Martinez',
    headline: 'ML Engineer',
    bio: 'Machine learning specialist focused on deep learning and NLP.',
    profileImageUrl: 'assets/profile_pics/sarah.webp',
    skills: ['Python', 'TensorFlow', 'PyTorch', 'SQL'],
    yearsExperience: 7,
    matchScore: 92,
  ),
  Candidate(
    id: '3',
    firstName: 'Michael',
    lastName: 'O\'Brien',
    headline: 'DevOps Engineer',
    bio: 'Cloud infrastructure expert with Kubernetes and AWS expertise.',
    profileImageUrl: 'assets/profile_pics/michael.webp',
    skills: ['Kubernetes', 'Docker', 'AWS', 'CI/CD'],
    yearsExperience: 7,
    matchScore: 86,
  ),
];
