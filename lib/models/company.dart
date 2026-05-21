class JobPosition {
  final String name;
  final String description;
  final String salaryRange;
  final String imageUrl;

  const JobPosition({
    this.name = '',
    this.description = '',
    this.salaryRange = '',
    this.imageUrl = '',
  });

  factory JobPosition.fromJson(Map<String, dynamic> json) {
    return JobPosition(
      name: (json['name'] ?? '') as String,
      description: (json['description'] ?? '') as String,
      salaryRange: (json['salary_range'] ?? json['salaryRange'] ?? '') as String,
      imageUrl: (json['image_url'] ?? json['imageUrl'] ?? '') as String,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is JobPosition &&
        other.name == name &&
        other.description == description &&
        other.salaryRange == salaryRange &&
        other.imageUrl == imageUrl;
  }

  @override
  int get hashCode => Object.hash(name, description, salaryRange, imageUrl);
}

class Company {
  final String id;
  final String name;
  final String industry;
  final String address;
  final String attributes;
  final String imageUrl;
  // String imageCredits;
  final double distance;
  final double rating;
  final List<JobPosition> jobs;

  const Company([
    this.id = '',
    this.name = '',
    this.industry = '',
    this.address = '',
    this.attributes = '',
    this.imageUrl = '',
    this.distance = 0,
    this.rating = 0,
    this.jobs = const [],
  ]);

  factory Company.fromJson(Map<String, dynamic> json) {
    return Company(
      (json['id'] ?? '') as String,
      (json['name'] ?? '') as String,
      (json['industry'] ?? '') as String,
      (json['address'] ?? '') as String,
      (json['attributes'] ?? '') as String,
      (json['image_url'] ?? json['imageUrl'] ?? '') as String,
      ((json['distance'] ?? 0) as num).toDouble(),
      ((json['rating'] ?? 0) as num).toDouble(),
      (json['jobs'] as List? ?? const [])
          .map((job) => JobPosition.fromJson(Map<String, dynamic>.from(job as Map)))
          .toList(),
    );
  }

  String getRatingAndDistance() {
    return '''Rating: ${rating.toStringAsFixed(1)} ★ | Jobs: ${jobs.length}''';
  }

  @override
  bool operator ==(Object other) {
    return other is Company &&
        other.id == id &&
        other.name == name &&
        other.industry == industry &&
        other.address == address &&
        other.attributes == attributes &&
        other.imageUrl == imageUrl &&
        other.distance == distance &&
        other.rating == rating &&
        _jobPositionListEquals(other.jobs, jobs);
  }

  @override
  int get hashCode => Object.hash(
        id,
        name,
        industry,
        address,
        attributes,
        imageUrl,
        distance,
        rating,
        Object.hashAll(jobs),
      );
}

bool _jobPositionListEquals(List<JobPosition> a, List<JobPosition> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

List<Company> companies = [
  Company(
    '0',
    'TechVision Inc',
    'Tech & Software',
    '123 Innovation Drive, San Francisco, CA 94105',
    'Software, Technology, Innovation',
    'assets/companies/techvision.webp',
    // 'https://images.unsplash.com/photo-1552664730-d307ca884978',
    2.1,
    4.8,
    [
      JobPosition(
        name: 'Senior Flutter Developer',
        description: 'Build mobile apps with Flutter for millions of users.',
        salaryRange: '\$120,000 - \$160,000',
        imageUrl: 'assets/job_roles/flutter.webp',
      ),
      JobPosition(
        name: 'Backend Engineer',
        description: 'Develop scalable backend systems using Node.js and Python.',
        salaryRange: '\$110,000 - \$150,000',
        imageUrl: 'assets/job_roles/backend.webp',
      ),
    ],
  ),
  Company(
    '1',
    'DataFlow Systems',
    'Data Science & AI',
    '456 Data Park, Seattle, WA 98101',
    'Machine Learning, Data Science, AI',
    'assets/companies/dataflow.webp',
    // 'https://images.unsplash.com/photo-1559163853-98e3e3cd3393',
    3.5,
    4.7,
    [
      JobPosition(
        name: 'ML Engineer',
        description: 'Develop machine learning models and deploy to production.',
        salaryRange: '\$130,000 - \$180,000',
        imageUrl: 'assets/job_roles/ml.webp',
      ),
      JobPosition(
        name: 'Data Analyst',
        description: 'Analyze complex datasets and create data visualizations.',
        salaryRange: '\$80,000 - \$120,000',
        imageUrl: 'assets/job_roles/data.webp',
      ),
    ],
  ),
  Company(
    '2',
    'CloudFirst Solutions',
    'Cloud Infrastructure',
    '789 Cloud Avenue, Austin, TX 78701',
    'Cloud, Infrastructure, DevOps',
    'assets/companies/cloudfirst.webp',
    // 'https://images.unsplash.com/photo-1451187580459-43490279c0fa',
    1.8,
    4.6,
    [
      JobPosition(
        name: 'DevOps Engineer',
        description: 'Build and maintain cloud infrastructure on AWS.',
        salaryRange: '\$110,000 - \$150,000',
        imageUrl: 'assets/job_roles/devops.webp',
      ),
    ],
  ),
];
