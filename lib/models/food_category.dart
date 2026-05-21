class JobCategory {
  final String name;
  final String imageUrl;

  const JobCategory({
    this.name = '',
    this.imageUrl = '',
  });

  factory JobCategory.fromJson(Map<String, dynamic> json) {
    return JobCategory(
      name: (json['name'] ?? '') as String,
      imageUrl: (json['image_url'] ?? json['imageUrl'] ?? '') as String,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is JobCategory &&
        other.name == name &&
        other.imageUrl == imageUrl;
  }

  @override
  int get hashCode => Object.hash(name, imageUrl);
}

List<JobCategory> categories = [
  JobCategory(
    name: 'Frontend',
    imageUrl: 'assets/categories/frontend.webp',
  ),
  JobCategory(
    name: 'Backend',
    imageUrl: 'assets/categories/backend.webp',
  ),
  JobCategory(
    name: 'Mobile',
    imageUrl: 'assets/categories/mobile.webp',
  ),
  JobCategory(
    name: 'Data Science',
    imageUrl: 'assets/categories/data.webp',
  ),
  JobCategory(
    name: 'DevOps',
    imageUrl: 'assets/categories/devops.webp',
  ),
];
